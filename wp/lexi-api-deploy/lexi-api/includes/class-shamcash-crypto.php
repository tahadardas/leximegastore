<?php
/**
 * Direct JWE (alg "dir", enc "A256GCM") in compact form, as ShamCash uses it.
 *
 * Format taken from the MIT-licensed reference SDK
 * https://github.com/OkToCode-L-L-C/Sham-Cash-PHP-SDK
 *
 * @package Lexi_API
 */

defined('ABSPATH') || exit;

class Lexi_ShamCash_Crypto
{
    private const HEADER = '{"alg":"dir","enc":"A256GCM","cty":"json"}';

    /** The raw 32-byte key, or an empty string when the secret is unusable. */
    public static function key(string $secret): string
    {
        $key = base64_decode($secret, true);
        return (false !== $key && 32 === strlen($key)) ? $key : '';
    }

    public static function encrypt(string $plaintext, string $key): string
    {
        $header = self::encode(self::HEADER);
        $iv = random_bytes(12);
        $tag = '';
        $cipher = openssl_encrypt($plaintext, 'aes-256-gcm', $key, OPENSSL_RAW_DATA, $iv, $tag, $header, 16);
        if (false === $cipher || 16 !== strlen($tag)) {
            return '';
        }

        return $header . '..' . self::encode($iv) . '.' . self::encode($cipher) . '.' . self::encode($tag);
    }

    /** Null when the token is malformed, altered or made with another key. */
    public static function decrypt(string $token, string $key): ?string
    {
        $parts = explode('.', $token);
        if (5 !== count($parts) || '' !== $parts[1]) {
            return null;
        }
        $header = json_decode((string) self::decode($parts[0]), true);
        if (
            !is_array($header)
            || 'dir' !== ($header['alg'] ?? null)
            || 'A256GCM' !== ($header['enc'] ?? null)
        ) {
            return null;
        }
        $iv = (string) self::decode($parts[2]);
        $cipher = (string) self::decode($parts[3]);
        $tag = (string) self::decode($parts[4]);
        if (12 !== strlen($iv) || 16 !== strlen($tag)) {
            return null;
        }
        $plain = openssl_decrypt($cipher, 'aes-256-gcm', $key, OPENSSL_RAW_DATA, $iv, $tag, $parts[0]);

        return false === $plain ? null : $plain;
    }

    private static function encode(string $bytes): string
    {
        return rtrim(strtr(base64_encode($bytes), '+/', '-_'), '=');
    }

    private static function decode(string $data)
    {
        return base64_decode(strtr($data, '-_', '+/'), false);
    }
}
