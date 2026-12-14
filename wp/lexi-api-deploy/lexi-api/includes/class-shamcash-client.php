<?php
/**
 * Boundary between the payment engine and the ShamCash e-payment API.
 *
 * The official contract (https://shamcash.sy/sc-epay-doc.pdf) has not been
 * reviewed, so no provider request, encryption or webhook format is
 * implemented. The default provider refuses every call and keeps electronic
 * payment unavailable. A real client is added here once the contract is read
 * and tested on staging.
 *
 * @package Lexi_API
 */

defined('ABSPATH') || exit;

interface Lexi_ShamCash_Provider
{
    public function is_contract_verified(): bool;

    /** @return string[] ISO-like currency codes the provider accepts. */
    public function supported_currencies(): array;

    /**
     * @param array{merchant_bill_number:string,amount:string,currency:string,redirect_url:string,callback_url:string} $bill
     * @return array{provider_ref:string,payment_url:string,expires_at:int}|WP_Error
     */
    public function create_bill(array $bill);

    /**
     * The authoritative status of a bill.
     *
     * @return array{merchant_bill_number:string,environment:string,status:string,amount:string,currency:string,provider_txn_id:string}|WP_Error
     *         status is pending, paid, failed, expired, cancelled or unknown.
     */
    public function get_bill(string $merchant_bill_number);

    /**
     * Authenticate a webhook. Its content is only a hint to query the bill.
     *
     * @return array{event_uid:string,merchant_bill_number:string}|WP_Error
     */
    public function parse_webhook(string $raw_body, array $headers);

    /**
     * @param array{merchant_bill_number:string,provider_txn_id:string,amount:string,currency:string,idempotency_key:string} $refund
     * @return array{status:string,provider_ref:string}|WP_Error status is succeeded, failed or unknown.
     */
    public function refund(array $refund);
}

class Lexi_ShamCash_Unavailable_Client implements Lexi_ShamCash_Provider
{
    public function is_contract_verified(): bool
    {
        return false;
    }

    public function supported_currencies(): array
    {
        return array();
    }

    public function create_bill(array $bill)
    {
        return self::refuse();
    }

    public function get_bill(string $merchant_bill_number)
    {
        return self::refuse();
    }

    public function parse_webhook(string $raw_body, array $headers)
    {
        return self::refuse();
    }

    public function refund(array $refund)
    {
        return self::refuse();
    }

    private static function refuse(): WP_Error
    {
        return new WP_Error('shamcash_contract_unavailable', 'The ShamCash provider client is not implemented.');
    }
}
