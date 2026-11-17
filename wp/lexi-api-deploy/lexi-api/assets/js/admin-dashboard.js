(function () {
    'use strict';

    const config = window.LEXI_ADMIN || window.lexiAdminData || {};
    const root = document.getElementById('lexi-admin-root');

    if (!root) {
        return;
    }

    const pageRoot = root.closest('.lexi-admin-page') || root;

    const state = {
        activeTab: 'operations',
        loading: false,
        saving: false,
        lastLoadedAt: '',
        lastOperation: null,
        homeVersion: null,
        banners: [],
        sections: [],
        brands: [],
        categoriesStripSettings: null,
        categoriesStripItems: [],
        categoriesStripSearch: '',
        categoriesStripFilter: 'all',
        appSettings: null,
        discoveryTabs: [],
        discoveryItems: {},
        productSearch: {},
        quickOffers: [],
        firebaseSettings: null,
        firebaseDiagnostics: null,
        notificationDeviceStats: null,
        campaigns: [],
        campaignsPage: 1,
        campaignsTotal: 0,
        campaignsPerPage: 20,
        sendingNotification: false,
        savingFirebaseSettings: false,
        notificationTarget: 'broadcast',
        notificationType: 'manual',
        notificationUserId: '',
        notificationDeviceId: '',
        notificationTitle: '',
        notificationBody: '',
        notificationOpenMode: 'home',
        notificationDeepLink: '',
        notificationImageUrl: '',
        notificationSendPush: true,
        cooldownActive: false,

        // Operations center
        operationsErrors: {},
        dashboardSummary: null,
        orders: [],
        ordersPage: 1,
        ordersTotal: 0,
        ordersTotalPages: 1,
        ordersPerPage: 10,
        ordersFilterStatus: '',
        ordersFilterPayment: '',
        pendingShamcashOrders: [],
        pendingShamcashTotal: 0,
        couriers: [],
        courierReport: null,
        deliveryAudit: [],
        shippingCities: [],
        shippingSettings: null,
        notificationSettings: null,
        emailDiagnostics: null,
        emailTestNote: '',
        sendingTestEmail: false,

        // Support tickets
        tickets: [],
        ticketsPage: 1,
        ticketsTotal: 0,
        ticketsPerPage: 15,
        ticketsFilterStatus: '',
        ticketsFilterPriority: '',
        ticketsFilterCategory: '',
        ticketsSearchQuery: '',
        selectedTicketId: null,
        selectedTicketDetails: null,
        ticketReplyText: '',
        ticketNoteText: '',
        assigningAgentId: '',
        sendingReply: false,

        // Store intelligence
        intelRange: '30d',
        intelOverview: null,
        intelTrendingProducts: [],
        intelOpportunities: [],
        intelWishlistTop: [],
        intelSearchData: null,
        intelStockAlerts: null,
        intelLoading: false,
    };

    const pendingActions = new Set();

    const tabs = [
        { key: 'operations', label: 'مركز العمليات', icon: 'dashboard' },
        { key: 'shipping', label: 'الشحن والمدن', icon: 'location' },
        { key: 'banners', label: 'البانرات', icon: 'image' },
        { key: 'sections', label: 'أقسام الرئيسية', icon: 'view_quilt' },
        { key: 'brands', label: 'العلامات التجارية', icon: 'verified' },
        { key: 'categories_strip', label: 'التصنيفات وشريط الرئيسية', icon: 'category' },
        { key: 'discovery', label: 'أفضل اختياراتنا', icon: 'stars' },
        { key: 'quick_offers', label: 'العروض السريعة', icon: 'flash_on' },
        { key: 'notifications', label: 'الإشعارات', icon: 'notifications' },
        { key: 'support', label: 'الدعم', icon: 'support_agent' },
        { key: 'intel', label: 'الذكاء التجاري', icon: 'analytics' },
        { key: 'settings', label: 'الإعدادات', icon: 'settings' },
    ];

    const sectionTypes = [
        ['manual_products', 'منتجات يدوية'],
        ['category', 'تصنيف'],
        ['featured_products', 'منتجات مميزة'],
        ['brand_rail', 'تصفح بالعلامة التجارية'],
        ['product_discovery_tabs', 'تبويبات أفضل الاختيارات'],
        ['quick_offers', 'العروض السريعة'],
        ['new_arrivals', 'وصل حديثاً'],
    ];

    const discoverySources = [
        ['auto_new_arrivals', 'وصل حديثاً تلقائي'],
        ['manual_products', 'منتجات يدوية'],
    ];

    const iconKeys = [
        ['new_arrivals', 'وصل حديثاً'],
        ['best_sellers', 'أفضل المبيعات'],
        ['trending', 'الرائج الآن'],
        ['online_exclusive', 'حصري أونلاين'],
        ['weekly_deals', 'العروض الأسبوعية'],
        ['clearance', 'عروض التصفية'],
        ['refurbished', 'منتجات مجددة'],
    ];

    function apiRoot() {
        return String(config.restUrl || config.root || '').replace(/\/$/, '');
    }

    function normalizePath(path) {
        return String(path || '').replace(/^\//, '');
    }

    function endpoint(path) {
        return apiRoot() + '/' + normalizePath(path);
    }

    function esc(value) {
        return String(value == null ? '' : value)
            .replace(/&/g, '&amp;')
            .replace(/</g, '&lt;')
            .replace(/>/g, '&gt;')
            .replace(/"/g, '&quot;')
            .replace(/'/g, '&#039;');
    }

    function attr(value) {
        return esc(value).replace(/`/g, '&#096;');
    }

    function asArray(value) {
        return Array.isArray(value) ? value : [];
    }

    function searchState(tabId) {
        const value = state.productSearch[tabId];
        if (Array.isArray(value)) {
            return { query: '', items: value, loading: false, searched: value.length > 0 };
        }
        return Object.assign({ query: '', items: [], loading: false, searched: false }, value || {});
    }

    function unwrap(payload) {
        if (payload && typeof payload === 'object' && Object.prototype.hasOwnProperty.call(payload, 'data')) {
            return payload.data;
        }
        return payload;
    }

    function unwrapItems(payload) {
        const data = unwrap(payload);
        if (Array.isArray(data)) {
            return data;
        }
        if (data && Array.isArray(data.items)) {
            return data.items;
        }
        return [];
    }

    function extractErrorMessage(payload, fallback) {
        const defaultMessage = fallback || 'فشل الطلب.';
        if (!payload || typeof payload !== 'object') {
            return defaultMessage;
        }

        if (payload.error && payload.error.message) {
            return payload.error.message;
        }

        if (payload.message) {
            return payload.message;
        }

        if (payload.data && payload.data.message) {
            return payload.data.message;
        }

        return defaultMessage;
    }

    function createRequestError(response, payload, fallback) {
        const error = new Error(extractErrorMessage(payload, fallback));
        error.status = response ? response.status : 0;
        error.code = payload && (payload.code || (payload.error && payload.error.code)) ? (payload.code || payload.error.code) : 'request_failed';
        error.trace_id = payload && (payload.trace_id || (payload.error && payload.error.trace_id)) ? (payload.trace_id || payload.error.trace_id) : null;
        error.payload = payload || null;
        return error;
    }

    async function request(path, options = {}) {
        if (!apiRoot()) {
            throw new Error('لم يتم تحميل إعدادات REST API.');
        }

        const method = options.method || 'GET';
        const headers = Object.assign({
            'X-WP-Nonce': config.nonce || '',
        }, options.headers || {});

        const init = {
            method,
            headers,
            credentials: 'same-origin',
        };

        if (options.body !== undefined) {
            headers['Content-Type'] = 'application/json';
            init.body = JSON.stringify(options.body);
        }

        let response;
        try {
            response = await fetch(endpoint(path), init);
        } catch (netError) {
            const error = new Error('فشل الاتصال بالخادم. تحقق من شبكة الإنترنت.');
            error.status = 0;
            error.code = 'network_error';
            error.payload = null;
            throw error;
        }

        const text = await response.text();
        let payload = null;

        if (text) {
            try {
                payload = JSON.parse(text);
            } catch (error) {
                if (response.ok) {
                    return text;
                }
                const err = new Error('استجابة الخادم ليست JSON صالحة.');
                err.status = response.status;
                err.code = 'invalid_json';
                err.payload = text;
                throw err;
            }
        }

        if (!response.ok || (payload && payload.success === false)) {
            const message = payload && payload.message ? payload.message : 'فشل الطلب.';
            throw createRequestError(response, payload, message);
        }

        return payload;
    }

    function toast(message, isError) {
        let stack = document.querySelector('.lexi-toast-stack');
        if (!stack) {
            stack = document.createElement('div');
            stack.className = 'lexi-toast-stack';
            pageRoot.appendChild(stack);
        }

        const item = document.createElement('div');
        item.className = 'lexi-toast' + (isError ? ' is-error' : '');
        item.textContent = message;
        stack.appendChild(item);
        window.setTimeout(() => item.remove(), isError ? 5200 : 3200);
    }

    function friendlyError(error, fallback) {
        if (window.console && typeof window.console.error === 'function') {
            window.console.error('[Lexi Admin Error]', {
                message: error ? error.message : '',
                status: error ? error.status : 0,
                code: error ? error.code : '',
                trace_id: error ? error.trace_id : null
            });
        }
        
        let msg = '';
        if (error && error.message) {
            msg = error.message;
        } else {
            msg = fallback || 'تعذر تنفيذ العملية حالياً. تحقق من الاتصال وحاول مرة أخرى.';
        }
        
        if (error && error.trace_id) {
            msg += ' (Trace ID: ' + error.trace_id + ')';
        }
        return msg;
    }

    async function withPendingAction(key, callback) {
        if (pendingActions.has(key)) {
            return undefined;
        }

        pendingActions.add(key);
        render();

        try {
            return await callback();
        } finally {
            pendingActions.delete(key);
            render();
        }
    }

    function isPendingAction(key) {
        return pendingActions.has(key);
    }

    function pendingAttr(key) {
        return isPendingAction(key) ? ' disabled aria-busy="true"' : '';
    }

    function pendingText(key, loadingText, defaultText) {
        return isPendingAction(key) ? loadingText : defaultText;
    }

    async function commitAndVerify({
        actionKey,
        requestFn,
        reloadFn,
        verifyFn,
        successMessage,
        failureMessage,
        rollbackFn,
    }) {
        return withPendingAction(actionKey, async () => {
            try {
                const response = await requestFn();
                const reloaded = await reloadFn();
                const verified = await verifyFn(reloaded, response);
                if (!verified) {
                    throw new Error('تم تنفيذ الطلب لكن التغيير لم يظهر بعد إعادة التحميل.');
                }
                await loadHomeVersion().catch(() => {});
                state.lastOperation = {
                    ok: true,
                    message: successMessage,
                    at: currentDateTime(),
                };
                toast(successMessage);
                render();
                return response;
            } catch (error) {
                if (typeof rollbackFn === 'function') {
                    await rollbackFn().catch(() => {});
                }
                state.lastOperation = {
                    ok: false,
                    message: friendlyError(error, failureMessage),
                    at: currentDateTime(),
                };
                toast(state.lastOperation.message, true);
                render();
                return null;
            }
        });
    }

    function confirmAction(message) {
        return new Promise((resolve) => {
            const backdrop = document.createElement('div');
            backdrop.className = 'lexi-confirm-backdrop';
            backdrop.innerHTML = [
                '<div class="lexi-confirm-dialog" role="dialog" aria-modal="true">',
                '<h3>تأكيد الإجراء</h3>',
                '<p>' + esc(message) + '</p>',
                '<div class="lexi-confirm-actions">',
                '<button type="button" class="button" data-confirm="cancel">إلغاء</button>',
                '<button type="button" class="button button-primary" data-confirm="ok">تأكيد</button>',
                '</div>',
                '</div>',
            ].join('');
            pageRoot.appendChild(backdrop);

            backdrop.addEventListener('click', (event) => {
                const target = event.target;
                if (!(target instanceof HTMLElement)) {
                    return;
                }
                if (target.dataset.confirm === 'ok') {
                    backdrop.remove();
                    resolve(true);
                } else if (target.dataset.confirm === 'cancel' || target === backdrop) {
                    backdrop.remove();
                    resolve(false);
                }
            });
        });
    }

    function dashicon(name) {
        const mapping = {
            'image': 'format-image',
            'view_quilt': 'view-quilt',
            'verified': 'yes-alt',
            'stars': 'star-filled',
            'flash_on': 'clock',
            'notifications': 'megaphone',
            'support_agent': 'admin-comments',
            'analytics': 'chart-bar',
            'settings': 'admin-generic'
        };
        const mappedName = mapping[name] || name;
        return '<span class="dashicons dashicons-' + attr(mappedName) + '" aria-hidden="true"></span>';
    }

    function bool(value) {
        return value === true || value === 1 || value === '1' || value === 'true';
    }

    function numberValue(value, fallback = 0) {
        const parsed = Number.parseInt(value, 10);
        return Number.isFinite(parsed) ? parsed : fallback;
    }

    function currentDateTime() {
        try {
            return new Intl.DateTimeFormat('ar-SY', {
                dateStyle: 'medium',
                timeStyle: 'short',
            }).format(new Date());
        } catch (error) {
            return new Date().toLocaleString();
        }
    }

    function toDateTimeLocalInput(value) {
        if (!value) return '';
        const date = new Date(value);
        if (Number.isNaN(date.getTime())) return '';
        const pad = (part) => String(part).padStart(2, '0');
        return [
            date.getFullYear(), '-', pad(date.getMonth() + 1), '-', pad(date.getDate()),
            'T', pad(date.getHours()), ':', pad(date.getMinutes()),
        ].join('');
    }

    function dateTimeLocalToUnixSeconds(value) {
        const date = new Date(String(value || ''));
        if (Number.isNaN(date.getTime())) return 0;
        return Math.floor(date.getTime() / 1000);
    }

    function colorToCss(value, fallback) {
        const raw = String(value || '').trim().replace(/^#/, '');
        if (/^[0-9a-fA-F]{8}$/.test(raw)) {
            return '#' + raw.slice(2);
        }
        if (/^[0-9a-fA-F]{6}$/.test(raw)) {
            return '#' + raw;
        }
        return fallback;
    }

    function cssToArgb(value, fallback) {
        const raw = String(value || '').trim().replace(/^#/, '');
        if (/^[0-9a-fA-F]{8}$/.test(raw)) {
            return raw.toUpperCase();
        }
        if (/^[0-9a-fA-F]{6}$/.test(raw)) {
            return ('FF' + raw).toUpperCase();
        }
        return fallback;
    }

    function normalizeColorForCompare(value) {
        const raw = String(value || '').trim().replace(/^#/, '').toUpperCase();
        if (/^[0-9A-F]{6}$/.test(raw)) {
            return 'FF' + raw;
        }
        if (/^[0-9A-F]{8}$/.test(raw)) {
            return raw;
        }
        return '';
    }

    function assertValidOptionalColor(value, label) {
        const raw = String(value || '').trim();
        if (raw && !isValidHexColor(raw)) {
            throw new Error(label + ' غير صالح. استخدم #RRGGBB أو AARRGGBB.');
        }
    }

    function assertSavedColorMatches(expected, actual, label) {
        const expectedColor = normalizeColorForCompare(expected);
        const actualColor = normalizeColorForCompare(actual);
        if (expectedColor && actualColor !== expectedColor) {
            throw new Error('تم الحفظ لكن ' + label + ' المحفوظ لا يطابق اللون المطلوب.');
        }
        if (!expectedColor && actualColor) {
            throw new Error('تم الحفظ لكن ' + label + ' لم يتم تفريغه كما طلبت.');
        }
    }

    function renderFatalDashboardError(error) {
        return [
            '<div class="lexi-fatal-error" style="padding: 24px; background: #fff; border-right: 4px solid #d63638; margin: 20px 0; box-shadow: 0 1px 3px rgba(0,0,0,.1);">',
            '<h2 style="color: #d63638; margin-top: 0;">حدث خطأ فادح في لوحة التحكم</h2>',
            '<p><strong>التفاصيل:</strong> ' + esc(error.message || error) + '</p>',
            '<button type="button" class="button button-primary" data-action="refresh">' + dashicon('update') + 'إعادة المحاولة</button>',
            '</div>'
        ].join('');
    }

    function renderEmptyState(message) {
        return [
            '<div class="lexi-empty-state" style="padding: 40px; text-align: center; background: #fff; border: 1px dashed #ccc; border-radius: 4px;">',
            '<p style="font-size: 16px; color: #666; margin: 0 0 16px 0;">' + esc(message) + '</p>',
            '<button type="button" class="button" data-action="refresh-active-tab">' + dashicon('update') + 'إعادة تحميل التبويب</button>',
            '</div>'
        ].join('');
    }

    function renderActiveTab() {
        if (state.loading) {
            return '<div class="lexi-loading">جاري تحميل البيانات...</div>';
        }
        try {
            switch (state.activeTab) {
                case 'operations':
                    return typeof renderOperationsPanel === 'function' ? renderOperationsPanel() : renderEmptyState('هذا التبويب غير متاح حالياً أو لم يتم تحميله.');
                case 'shipping':
                    return typeof renderShippingPanel === 'function' ? renderShippingPanel() : renderEmptyState('هذا التبويب غير متاح حالياً أو لم يتم تحميله.');
                case 'banners':
                    return typeof renderBannersPanel === 'function' ? renderBannersPanel() : renderEmptyState('هذا التبويب غير متاح حالياً أو لم يتم تحميله.');
                case 'sections':
                    return typeof renderSectionsPanel === 'function' ? renderSectionsPanel() : renderEmptyState('هذا التبويب غير متاح حالياً أو لم يتم تحميله.');
                case 'brands':
                    return typeof renderBrandsPanel === 'function' ? renderBrandsPanel() : renderEmptyState('هذا التبويب غير متاح حالياً أو لم يتم تحميله.');
                case 'categories_strip':
                    return typeof renderCategoriesStripPanel === 'function' ? renderCategoriesStripPanel() : renderEmptyState('هذا التبويب غير متاح حالياً أو لم يتم تحميله.');
                case 'discovery':
                    return typeof renderDiscoveryPanel === 'function' ? renderDiscoveryPanel() : renderEmptyState('هذا التبويب غير متاح حالياً أو لم يتم تحميله.');
                case 'quick_offers':
                    return typeof renderQuickOffersPanel === 'function' ? renderQuickOffersPanel() : renderEmptyState('هذا التبويب غير متاح حالياً أو لم يتم تحميله.');
                case 'notifications':
                    return typeof renderNotificationsPanel === 'function' ? renderNotificationsPanel() : renderEmptyState('هذا التبويب غير متاح حالياً أو لم يتم تحميله.');
                case 'support':
                    return typeof renderSupportPanel === 'function' ? renderSupportPanel() : renderEmptyState('هذا التبويب غير متاح حالياً أو لم يتم تحميله.');
                case 'intel':
                    return typeof renderIntelPanel === 'function' ? renderIntelPanel() : renderEmptyState('هذا التبويب غير متاح حالياً أو لم يتم تحميله.');
                case 'settings':
                    return typeof renderSettingsPanel === 'function' ? renderSettingsPanel() : renderEmptyState('هذا التبويب غير متاح حالياً أو لم يتم تحميله.');
                default:
                    return typeof renderOperationsPanel === 'function' ? renderOperationsPanel() : renderEmptyState('هذا التبويب غير متاح حالياً أو لم يتم تحميله.');
            }
        } catch (error) {
            return renderFatalDashboardError(error);
        }
    }

    function setActiveTab(key) {
        state.activeTab = key;
        render();
        loadActiveTab();
    }

    function renderApp() {
        return [
            '<div class="lexi-admin-shell">',
            renderHeader(),
            renderTabs(),
            '<div class="lexi-admin-panel">',
            renderActiveTab(),
            '</div>',
            '</div>',
        ].join('');
    }

    function render() {
        try {
            root.innerHTML = renderApp();
        } catch (error) {
            root.innerHTML = renderFatalDashboardError(error);
        }
    }

    function renderHeader() {
        const lastLoaded = state.lastLoadedAt ? 'آخر تحديث: ' + esc(state.lastLoadedAt) : 'لم يتم تحميل البيانات بعد';
        const version = state.homeVersion && state.homeVersion.version ? 'إصدار الرئيسية: ' + esc(state.homeVersion.version) : 'إصدار الرئيسية غير محمل';
        const lastOperation = state.lastOperation
            ? '<p class="lexi-admin-subtitle lexi-admin-status ' + (state.lastOperation.ok ? 'is-ok' : 'is-error') + '">' + esc(state.lastOperation.ok ? 'آخر عملية ناجحة: ' : 'آخر عملية فاشلة: ') + esc(state.lastOperation.message) + ' · ' + esc(state.lastOperation.at) + '</p>'
            : '';

        return [
            '<header class="lexi-admin-header">',
            '<div>',
            '<h1 class="lexi-admin-title">لوحة تحكم ليكسي</h1>',
            '<p class="lexi-admin-subtitle">مركز إدارة تطبيق Lexi Mega Store: العمليات، الطلبات، الإشعارات، الدعم، المحتوى، والتقارير من داخل WordPress.</p>',
            '<p class="lexi-admin-subtitle">' + lastLoaded + ' · ' + version + '</p>',
            lastOperation,
            '</div>',
            '<div class="lexi-admin-actions">',
            '<button type="button" class="button" data-action="refresh">' + dashicon('update') + 'تحديث البيانات</button>',
            '<button type="button" class="button" data-action="refresh-active-tab">' + dashicon('update') + 'إعادة تحميل التبويب الحالي</button>',
            '<a class="button" href="admin.php?page=wc-orders">' + dashicon('list-view') + 'طلبات WooCommerce</a>',
            '</div>',
            '</header>',
        ].join('');
    }

    function renderTabs() {
        return [
            '<nav class="lexi-admin-tabs" style="display:flex;flex-wrap:wrap;overflow:visible;gap:8px;max-width:100%;" aria-label="أقسام لوحة ليكسي">',
            tabs.map((tab) => {
                const active = state.activeTab === tab.key ? ' is-active' : '';
                return '<button type="button" class="lexi-admin-tab' + active + '" data-tab="' + attr(tab.key) + '" style="flex:0 1 auto;white-space:nowrap;">' + dashicon(tab.icon) + esc(tab.label) + '</button>';
            }).join(''),
            '</nav>',
        ].join('');
    }

    function renderActivePanel() {
        if (state.loading) {
            return '<div class="lexi-loading">جاري تحميل البيانات...</div>';
        }

        if (state.activeTab === 'operations') {
            return renderOperationsPanel();
        }
        if (state.activeTab === 'shipping') {
            return renderShippingPanel();
        }
        if (state.activeTab === 'banners') {
            return renderBannersPanel();
        }
        if (state.activeTab === 'sections') {
            return renderSectionsPanel();
        }
        if (state.activeTab === 'brands') {
            return renderBrandsPanel();
        }
        if (state.activeTab === 'categories_strip') {
            return renderCategoriesStripPanel();
        }
        if (state.activeTab === 'discovery') {
            return renderDiscoveryPanel();
        }
        if (state.activeTab === 'quick_offers') {
            return renderQuickOffersPanel();
        }
        if (state.activeTab === 'notifications') {
            return renderNotificationsPanel();
        }
        if (state.activeTab === 'support') {
            return renderSupportPanel();
        }
        if (state.activeTab === 'intel') {
            return renderIntelPanel();
        }
        return renderSettingsPanel();
    }

    async function loadActiveTab() {
        try {
            state.loading = true;
            render();
            if (state.activeTab === 'operations') {
                await loadOperationsData();
            } else if (state.activeTab === 'shipping') {
                await loadShippingData();
            } else if (state.activeTab === 'banners') {
                await loadBanners();
            } else if (state.activeTab === 'sections') {
                await loadSections();
            } else if (state.activeTab === 'brands') {
                await loadBrands();
            } else if (state.activeTab === 'categories_strip') {
                await loadCategoriesStrip();
            } else if (state.activeTab === 'discovery') {
                await loadDiscoveryTabs();
            } else if (state.activeTab === 'quick_offers') {
                await loadQuickOffers();
            } else if (state.activeTab === 'notifications') {
                await Promise.all([loadFirebaseSettings(), loadCampaigns(1), loadNotificationDeviceStats().catch(() => {}), loadCategoriesStrip().catch(() => {})]);
            } else if (state.activeTab === 'support') {
                await loadTickets(1);
            } else if (state.activeTab === 'intel') {
                await loadIntelData();
            } else {
                await Promise.all([loadHomeVersion(), loadAppSettings()]);
            }
            state.lastLoadedAt = currentDateTime();
        } catch (error) {
            toast(friendlyError(error, 'تعذر تحميل البيانات حالياً.'), true);
        } finally {
            state.loading = false;
            render();
        }
    }

    async function loadHomeVersion() {
        try {
            const payload = await request('home/version');
            state.homeVersion = unwrap(payload);
        } catch (error) {
            state.homeVersion = null;
        }
    }

    async function loadAppSettings() {
        const payload = unwrap(await request('admin/app-settings'));
        state.appSettings = payload.settings || {};
    }

    function normalizeAppSettings(settings) {
        const defaults = {
            maintenance_mode_enabled: false,
            maintenance_message_ar: 'التطبيق تحت الصيانة حالياً. نعود قريباً.',
            force_update_enabled: false,
            minimum_android_version: '',
            minimum_ios_version: '',
            latest_android_version: '',
            latest_ios_version: '',
            android_store_url: '',
            ios_store_url: '',
            support_whatsapp: '',
            support_phone: '',
            support_email: '',
            business_hours: '',
            currency_code: 'SYP',
            currency_symbol_ar: 'ل.س',
            default_locale: 'ar_SY',
            home_auto_refresh_seconds: 60,
            show_out_of_stock_products: false,
            enable_guest_checkout: true,
            enable_wishlist: true,
            enable_reviews: true,
            enable_quick_offers: true,
            enable_ai_recommendations: true,
            enable_categories_auto_scroll: true,
        };
        return Object.assign({}, defaults, settings || {});
    }

    async function saveAppSettings() {
        const settings = normalizeAppSettings(state.appSettings);
        return commitAndVerify({
            actionKey: 'app-settings:save',
            requestFn: () => request('admin/app-settings', { method: 'PATCH', body: settings }),
            reloadFn: async () => {
                await loadAppSettings();
                return normalizeAppSettings(state.appSettings);
            },
            verifyFn: (reloaded) => {
                return bool(reloaded.maintenance_mode_enabled) === bool(settings.maintenance_mode_enabled) &&
                    String(reloaded.minimum_android_version || '') === String(settings.minimum_android_version || '') &&
                    bool(reloaded.enable_wishlist) === bool(settings.enable_wishlist);
            },
            successMessage: 'تم حفظ إعدادات التطبيق العامة وتحديث نسخة الرئيسية.',
            failureMessage: 'تعذر حفظ إعدادات التطبيق العامة.'
        });
    }

    async function refreshAll() {
        try {
            state.loading = true;
            render();
            await Promise.all([
                loadHomeVersion(),
                loadOperationsData().catch(() => {}),
                loadBanners(),
                loadSections(),
                loadBrands(),
                loadCategoriesStrip(),
                loadDiscoveryTabs(),
                loadQuickOffers().catch(() => {}),
                loadFirebaseSettings().catch(() => {}),
                loadNotificationDeviceStats().catch(() => {}),
                loadCampaigns(1).catch(() => {}),
                loadTickets(1).catch(() => {}),
                loadIntelData().catch(() => {}),
                loadAppSettings().catch(() => {}),
            ]);
            state.lastLoadedAt = currentDateTime();
            toast('تم تحديث بيانات لوحة ليكسي.');
        } catch (error) {
            toast(friendlyError(error, 'تعذر تحديث البيانات حالياً.'), true);
        } finally {
            state.loading = false;
            render();
        }
    }

    async function loadBanners() {
        const payload = await request('admin/merch/ad-banners');
        state.banners = unwrapItems(payload).map(normalizeBanner);
    }

    function normalizeBanner(item) {
        return {
            id: item.id ? String(item.id) : '',
            title: item.title || item.title_ar || '',
            subtitle: item.subtitle || item.subtitle_ar || '',
            image_url: item.image_url || item.image || '',
            link_url: item.link_url || '',
            cta_text: item.cta_text || '',
            badge_text: item.badge_text || item.badge || '',
            is_active: bool(item.is_active !== undefined ? item.is_active : true),
            show_overlay: bool(item.show_overlay),
            show_title: bool(item.show_title !== undefined ? item.show_title : true),
            show_subtitle: bool(item.show_subtitle !== undefined ? item.show_subtitle : true),
            show_cta: bool(item.show_cta),
            show_badge: bool(item.show_badge),
            show_scrim: bool(item.show_scrim),
            sort_order: numberValue(item.sort_order, 0),
        };
    }

    function renderBannersPanel() {
        return [
            renderToolbar('البانرات', 'تحكم بالصور والنصوص التي تظهر في بانر الصفحة الرئيسية.', '<button type="button" class="button button-primary" data-action="add-banner">' + dashicon('plus') + 'بانر جديد</button><button type="button" class="button button-primary" data-action="save-banners"' + pendingAttr('banners:save') + '>' + dashicon('saved') + pendingText('banners:save', 'جاري الحفظ...', 'حفظ كل البانرات') + '</button>'),
            state.banners.length ? '<div class="lexi-grid">' + state.banners.map(renderBannerCard).join('') + '</div>' : '<div class="lexi-empty">لا توجد بانرات حالياً.</div>',
        ].join('');
    }

    function renderBannerCard(banner, index) {
        const deleteKey = 'banner:delete:' + (banner.id || index);
        return [
            '<article class="lexi-card" data-kind="banner" data-index="' + index + '">',
            '<div class="lexi-card-header">',
            '<div><h3 class="lexi-card-title">' + esc(banner.title || 'بانر بدون عنوان') + '</h3><span class="lexi-card-meta">ID: ' + esc(banner.id || 'جديد') + ' · ترتيب ' + esc(banner.sort_order) + '</span></div>',
            activeBadge(banner.is_active),
            '</div>',
            '<div class="lexi-preview">' + imagePreview(banner.image_url, 'لا توجد صورة للبانر') + '</div>',
            '<div class="lexi-form-grid">',
            textField('title', 'العنوان', banner.title),
            textField('subtitle', 'الوصف', banner.subtitle),
            mediaField('image_url', 'رابط الصورة', banner.image_url, 'اختيار صورة'),
            textField('link_url', 'رابط الفتح', banner.link_url, 'url'),
            textField('cta_text', 'نص الزر', banner.cta_text),
            textField('badge_text', 'شارة صغيرة', banner.badge_text),
            numberField('sort_order', 'الترتيب', banner.sort_order),
            checkboxGroup([
                ['is_active', 'مفعل', banner.is_active],
                ['show_overlay', 'إظهار طبقة', banner.show_overlay],
                ['show_title', 'إظهار العنوان', banner.show_title],
                ['show_subtitle', 'إظهار الوصف', banner.show_subtitle],
                ['show_cta', 'إظهار الزر', banner.show_cta],
                ['show_badge', 'إظهار الشارة', banner.show_badge],
                ['show_scrim', 'تدرج خلفي', banner.show_scrim],
            ]),
            '</div>',
            '<div class="lexi-row-actions">',
            '<button type="button" class="button" data-action="duplicate-banner">تكرار</button>',
            '<button type="button" class="button button-link-delete" data-action="delete-banner"' + pendingAttr(deleteKey) + '>' + pendingText(deleteKey, 'جاري الحذف...', 'حذف') + '</button>',
            '</div>',
            '</article>',
        ].join('');
    }

    async function saveBanners() {
        const expectedBanners = state.banners.map((banner) => normalizeBanner(banner));
        const expectedIds = expectedBanners.map((banner) => String(banner.id || '')).filter(Boolean);
        const expectedCount = expectedBanners.length;

        for (let i = 0; i < state.banners.length; i++) {
            const b = state.banners[i];
            if (!b.image_url || !b.image_url.trim()) {
                toast('صورة البانر مطلوبة قبل الحفظ (البانر #' + (i + 1) + ').', true);
                return;
            }
            if (b.sort_order === undefined || b.sort_order === null || isNaN(Number(b.sort_order))) {
                toast('ترتيب البانر مطلوب ويجب أن يكون رقماً صحيحاً (البانر #' + (i + 1) + ').', true);
                return;
            }
            if (b.link_url && !(/^https?:\/\//i.test(b.link_url.trim()) || b.link_url.trim().startsWith('/'))) {
                toast('رابط فتح البانر يجب أن يبدأ بـ http:// أو https:// أو / للمسارات الداخلية (البانر #' + (i + 1) + ').', true);
                return;
            }
        }

        return commitAndVerify({
            actionKey: 'banners:save',
            requestFn: () => request('admin/merch/ad-banners', {
                method: 'PATCH',
                body: {
                    items: state.banners.map((banner) => Object.assign({}, banner, {
                        title_ar: banner.title,
                        subtitle_ar: banner.subtitle,
                        badge: banner.badge_text,
                    })),
                },
            }),
            reloadFn: async () => {
                await loadBanners();
                return state.banners;
            },
            verifyFn: (reloaded) => {
                if (reloaded.length !== expectedCount) {
                    return false;
                }
                if (expectedIds.length > 0) {
                    const reloadedIds = reloaded.map((banner) => String(banner.id || ''));
                    return expectedIds.every((id) => reloadedIds.includes(id));
                }
                return true;
            },
            successMessage: 'تم حفظ البانرات وتحديث كاش الرئيسية بنجاح.',
            failureMessage: 'تعذر حفظ البانرات حالياً.'
        });
    }

    async function loadSections() {
        const payload = await request('admin/merch/home-sections');
        state.sections = unwrapItems(payload).map(normalizeSection);
    }

    function normalizeSection(item) {
        return {
            id: numberValue(item.id, 0),
            title_ar: item.title_ar || '',
            subtitle_ar: item.subtitle_ar || '',
            type: item.type || 'manual_products',
            layout: item.layout || '',
            show_view_all: bool(item.show_view_all),
            view_all_url: item.view_all_url || '',
            icon: item.icon || '',
            background_color: item.background_color || '',
            accent_color: item.accent_color || '',
            term_id: item.term_id || '',
            term_name: item.term_name || '',
            items_count: numberValue(item.items_count, 0),
            sort_order: numberValue(item.sort_order, 0),
            is_active: bool(item.is_active !== undefined ? item.is_active : true),
        };
    }

    function renderSectionsPanel() {
        return [
            renderToolbar('أقسام الصفحة الرئيسية', 'رتب أقسام التطبيق واحرص أن تأتي التصنيفات ثم البانر ثم العلامات التجارية ثم أفضل الاختيارات.', '<button type="button" class="button button-primary" data-action="add-section">' + dashicon('plus') + 'قسم جديد</button>'),
            state.sections.length ? '<div class="lexi-table-card">' + renderSectionsTable() + '</div>' : '<div class="lexi-empty">لا توجد أقسام محفوظة.</div>',
        ].join('');
    }

    function renderSectionsTable() {
        return [
            '<table class="wp-list-table widefat striped">',
            '<thead><tr><th>العنوان</th><th>النوع</th><th>Layout</th><th>الترتيب</th><th>الحالة</th><th>المنتجات</th><th>إجراءات</th></tr></thead>',
            '<tbody>',
            state.sections.map((section, index) => {
                const saveKey = 'section:save:' + (section.id || index);
                const deleteKey = 'section:delete:' + (section.id || index);
                return [
                    '<tr data-kind="section" data-index="' + index + '">',
                    '<td><input type="text" data-field="title_ar" value="' + attr(section.title_ar) + '"><small class="lexi-card-meta">' + esc(section.subtitle_ar || '') + '</small></td>',
                    '<td>' + selectField('type', section.type, sectionTypes) + '</td>',
                    '<td><input type="text" data-field="layout" value="' + attr(section.layout) + '" placeholder="circle_navigation_tabs"></td>',
                    '<td><input type="number" data-field="sort_order" value="' + attr(section.sort_order) + '" min="0"></td>',
                    '<td>' + checkboxInline('is_active', 'مفعل', section.is_active) + '</td>',
                    '<td>' + esc(section.items_count) + '</td>',
                    '<td><button type="button" class="button button-small" data-action="save-section"' + pendingAttr(saveKey) + '>' + pendingText(saveKey, 'جاري الحفظ...', 'حفظ') + '</button> <button type="button" class="button button-link-delete" data-action="delete-section"' + pendingAttr(deleteKey) + '>' + pendingText(deleteKey, 'جاري الحذف...', 'حذف') + '</button></td>',
                    '</tr>',
                    '<tr data-kind="section" data-index="' + index + '"><td colspan="7"><div class="lexi-form-grid">',
                    textField('subtitle_ar', 'وصف القسم', section.subtitle_ar),
                    textField('view_all_url', 'رابط عرض الكل', section.view_all_url),
                    textField('icon', 'مفتاح الأيقونة', section.icon),
                    textField('term_id', 'ID التصنيف عند نوع category', section.term_id, 'number'),
                    categoryStripColorFieldV2('background_color', 'لون الخلفية ARGB', section.background_color),
                    categoryStripColorFieldV2('accent_color', 'لون التمييز ARGB', section.accent_color),
                    '<div class="lexi-field is-wide">' + checkboxInline('show_view_all', 'إظهار عرض الكل', section.show_view_all) + '</div>',
                    '</div></td></tr>',
                ].join('');
            }).join(''),
            '</tbody></table>',
        ].join('');
    }

    function isValidHexColor(color) {
        if (!color) return true;
        const clean = String(color).trim().replace(/^#/, '');
        return /^[0-9a-fA-F]{6}$/.test(clean) || /^[0-9a-fA-F]{8}$/.test(clean);
    }

    async function saveSection(index) {
        const section = state.sections[index];
        if (!section || !section.title_ar.trim()) {
            toast('عنوان القسم مطلوب.', true);
            return;
        }

        const cleanBg = String(section.background_color || '').trim();
        const cleanAccent = String(section.accent_color || '').trim();

        try {
            assertValidOptionalColor(cleanBg, 'لون خلفية القسم');
            assertValidOptionalColor(cleanAccent, 'لون تمييز القسم');
        } catch (error) {
            toast(friendlyError(error, 'لون القسم غير صالح.'), true);
            return;
        }

        const body = Object.assign({}, section, {
            sort_order: numberValue(section.sort_order, 0),
            term_id: section.term_id ? numberValue(section.term_id, 0) : null,
            background_color: cssToArgb(section.background_color, ''),
            accent_color: cssToArgb(section.accent_color, ''),
        });

        const isNew = !body.id;
        const actionKey = 'section:save:' + (body.id || index);

        return commitAndVerify({
            actionKey,
            requestFn: () => request(isNew ? 'admin/merch/home-sections' : 'admin/merch/home-sections/' + body.id, {
                method: isNew ? 'POST' : 'PATCH',
                body,
            }),
            reloadFn: async () => {
                await loadSections();
                return state.sections;
            },
            verifyFn: (reloaded) => {
                const savedSection = reloaded.find((item) => (
                    isNew
                        ? item.title_ar === body.title_ar && item.sort_order === body.sort_order
                        : Number(item.id) === Number(body.id)
                ));
                if (!savedSection) {
                    return false;
                }
                assertSavedColorMatches(body.background_color, savedSection.background_color, 'لون خلفية القسم');
                assertSavedColorMatches(body.accent_color, savedSection.accent_color, 'لون تمييز القسم');
                return true;
            },
            successMessage: 'تم حفظ القسم بنجاح وتحديث كاش الصفحة الرئيسية.',
            failureMessage: 'تعذر حفظ القسم حالياً.'
        });
    }

    async function loadBrands() {
        const payload = await request('admin/merch/brands');
        state.brands = unwrapItems(payload).map(normalizeBrand);
    }

    function normalizeBrand(item) {
        return {
            id: numberValue(item.id, 0),
            name: item.name || '',
            slug: item.slug || '',
            logo_url: item.logo_url || item.image_url || item.logo || item.image || item.thumbnail || '',
            products_count: numberValue(item.products_count, 0),
            sort_order: numberValue(item.sort_order, 0),
            is_active: bool(item.is_active !== undefined ? item.is_active : true),
        };
    }

    function renderBrandsPanel() {
        return [
            renderToolbar('تصفح بالعلامة التجارية', 'لا يتم إخفاء العلامة إذا لم تكن لها صورة، وسيظهر الاسم كبديل في التطبيق.', '<button type="button" class="button button-primary" data-action="add-brand">' + dashicon('plus') + 'علامة جديدة</button>'),
            state.brands.length ? '<div class="lexi-grid">' + state.brands.map(renderBrandCard).join('') + '</div>' : '<div class="lexi-empty">لا توجد علامات تجارية بعد.</div>',
        ].join('');
    }

    function renderBrandCard(brand, index) {
        const saveKey = 'brand:save:' + (brand.id || index);
        const deleteKey = 'brand:delete:' + (brand.id || index);
        return [
            '<article class="lexi-card" data-kind="brand" data-index="' + index + '">',
            '<div class="lexi-card-header">',
            '<div><h3 class="lexi-card-title">' + esc(brand.name || 'علامة بدون اسم') + '</h3><span class="lexi-card-meta">منتجات: ' + esc(brand.products_count) + ' · ترتيب ' + esc(brand.sort_order) + '</span></div>',
            activeBadge(brand.is_active),
            '</div>',
            '<div class="lexi-preview lexi-brand-logo-preview">' + imagePreview(brand.logo_url, brand.name || 'لا توجد صورة') + '</div>',
            '<div class="lexi-form-grid">',
            textField('name', 'اسم العلامة', brand.name),
            textField('slug', 'Slug', brand.slug),
            mediaField('logo_url', 'رابط الشعار', brand.logo_url, 'اختيار شعار'),
            numberField('sort_order', 'الترتيب', brand.sort_order),
            '<div class="lexi-field is-wide">' + checkboxInline('is_active', 'مفعلة', brand.is_active) + '</div>',
            '</div>',
            '<div class="lexi-row-actions">',
            '<button type="button" class="button button-primary" data-action="save-brand"' + pendingAttr(saveKey) + '>' + pendingText(saveKey, 'جاري الحفظ...', 'حفظ') + '</button>',
            '<button type="button" class="button button-link-delete" data-action="delete-brand"' + pendingAttr(deleteKey) + '>' + pendingText(deleteKey, 'جاري الحذف...', 'حذف') + '</button>',
            '</div>',
            '</article>',
        ].join('');
    }

    async function saveBrand(index) {
        const brand = state.brands[index];
        if (!brand || !brand.name.trim()) {
            toast('اسم العلامة التجارية مطلوب.', true);
            return;
        }

        const body = {
            name: brand.name.trim(),
            slug: brand.slug.trim(),
            logo_url: brand.logo_url.trim(),
            sort_order: numberValue(brand.sort_order, 0),
            is_active: bool(brand.is_active),
        };

        const isNew = !brand.id;
        const actionKey = 'brand:save:' + (brand.id || index);

        return commitAndVerify({
            actionKey,
            requestFn: () => request(isNew ? 'admin/merch/brands' : 'admin/merch/brands/' + brand.id, {
                method: isNew ? 'POST' : 'PATCH',
                body,
            }),
            reloadFn: async () => {
                await loadBrands();
                return state.brands;
            },
            verifyFn: (reloaded) => {
                const savedBrand = reloaded.find((item) => (
                    isNew ? item.name === body.name : Number(item.id) === Number(brand.id)
                ));
                if (!savedBrand) {
                    return false;
                }
                return savedBrand.name === body.name &&
                       savedBrand.slug === body.slug &&
                       savedBrand.logo_url === body.logo_url &&
                       savedBrand.sort_order === body.sort_order &&
                       savedBrand.is_active === body.is_active;
            },
            successMessage: 'تم حفظ العلامة التجارية وتحديث كاش العلامات بنجاح.',
            failureMessage: 'تعذر حفظ العلامة التجارية حالياً.'
        });
    }

    async function loadCategoriesStrip() {
        const payload = unwrap(await request('admin/merch/categories-strip?_ts=' + Date.now()));
        state.categoriesStripSettings = payload.settings || {};
        state.categoriesStripItems = asArray(payload.items).map(normalizeCategoryStripItem);
    }

    function normalizeCategoryStripItem(item) {
        return {
            id: numberValue(item.id, 0),
            name: item.name || '',
            display_name: item.display_name || item.name || '',
            slug: item.slug || '',
            parent_id: numberValue(item.parent_id || item.parent, 0),
            depth: numberValue(item.depth, 0),
            count: numberValue(item.count, 0),
            image_url: item.image_url || item.image || '',
            visible_in_home_strip: bool(item.visible_in_home_strip),
            sort_order: numberValue(item.sort_order || item.strip_sort_order, 0),
            strip_label_ar: item.strip_label_ar || '',
            strip_icon_url: item.strip_icon_url || '',
            strip_background_color: item.strip_background_color || '',
            strip_card_background_color: item.strip_card_background_color || '',
            strip_border_color: item.strip_border_color || '',
            strip_circle_background_color: item.strip_circle_background_color || '',
            strip_accent_color: item.strip_accent_color || '',
            strip_text_color: item.strip_text_color || '',
        };
    }

    function normalizeCategoriesStripSettings(settings) {
        const defaults = {
            enabled: true,
            title_ar: 'تسوق حسب التصنيف',
            subtitle_ar: '',
            layout_style: 'circle_icons',
            auto_scroll_enabled: false,
            auto_scroll_speed: 3200,
            max_visible_items: 20,
            show_images: true,
            show_names: true,
            show_product_count: false,
            open_behavior: 'category_page',
            background_color: 'FFFFFFFF',
            text_color: 'FF111827',
            accent_color: 'FFFFC107',
            card_background_color: 'FFFFFFFF',
            card_border_color: 'FFE5E7EB',
        };
        return Object.assign({}, defaults, settings || {});
    }

    function categoryStripColorFieldV2(field, label, value) {
        const css = colorToCss(value, '#ffffff');
        const argb = cssToArgb(css, value || 'FFFFFFFF');
        return [
            '<div class="lexi-field lexi-color-field-wrap">',
            '<label>' + esc(label) + '</label>',
            '<div class="lexi-color-input-row">',
            '<input type="color" class="lexi-color-picker" data-color-target="' + attr(field) + '" value="' + attr(css) + '">',
            '<input type="text" class="lexi-color-code" data-field="' + attr(field) + '" value="' + attr(argb) + '" placeholder="AARRGGBB">',
            '<span class="lexi-color-preview" style="background:' + attr(css) + ';"></span>',
            '</div>',
            '</div>',
        ].join('');
    }

    function renderCategoriesStripPanel() {
        const settings = normalizeCategoriesStripSettings(state.categoriesStripSettings);
        const items = filterCategoriesStripItems();
        const visibleCount = state.categoriesStripItems.filter((item) => bool(item.visible_in_home_strip)).length;
        const appVisibleCount = state.categoriesStripItems.filter((item) => bool(item.visible_in_home_strip) && hasCategoryStripImage(item)).length;
        const totalCount = state.categoriesStripItems.length;
        return [
            renderToolbar('التصنيفات وشريط الرئيسية', 'تحكم كامل بشريط التصنيفات الذي يظهر في تطبيق Flutter: الظهور، الترتيب، الألوان، والصورة.', ''),
            renderCategoriesStripSettingsCard(settings),
            '<div class="lexi-toolbar is-compact">',
            '<div><h2>تصنيفات WooCommerce</h2><p>المفعّل: ' + esc(visibleCount) + ' من ' + esc(totalCount) + ' · سيظهر فعلياً في التطبيق: ' + esc(appVisibleCount) + '. لن يظهر التصنيف في شريط الصفحة الرئيسية إلا إذا كان مفعلاً ولديه صورة تصنيف حقيقية.</p></div>',
            '<div class="lexi-admin-actions">',
            '<input type="search" id="lexi-categories-strip-search" value="' + attr(state.categoriesStripSearch || '') + '" placeholder="ابحث عن تصنيف...">',
            '<select data-field="categories_strip_filter">',
            '<option value="all"' + (state.categoriesStripFilter === 'all' ? ' selected' : '') + '>الكل</option>',
            '<option value="visible"' + (state.categoriesStripFilter === 'visible' ? ' selected' : '') + '>الظاهرة</option>',
            '<option value="hidden"' + (state.categoriesStripFilter === 'hidden' ? ' selected' : '') + '>المخفية</option>',
            '</select>',
            '<button type="button" class="button" data-action="show-all-category-strip-items">إظهار الكل</button>',
            '<button type="button" class="button" data-action="hide-all-category-strip-items">إخفاء الكل</button>',
            '<button type="button" class="button button-primary" data-action="save-all-category-strip-items"' + pendingAttr('categories-strip:bulk') + '>' + pendingText('categories-strip:bulk', 'جاري الحفظ...', 'حفظ الكل') + '</button>',
            '</div>',
            '</div>',
            items.length ? '<div class="lexi-category-strip-list">' + items.map(renderCategoryStripItemCard).join('') + '</div>' : '<div class="lexi-empty">لا توجد تصنيفات مطابقة.</div>',
        ].join('');
    }

    function renderCategoriesStripSettingsCard(settings) {
        return [
            '<article class="lexi-card lexi-wide-card" data-kind="categories_strip_settings" data-index="0">',
            '<div class="lexi-card-header"><div><h3 class="lexi-card-title">إعدادات الشريط العامة</h3><span class="lexi-card-meta">تؤثر فوراً على payload التطبيق بعد الحفظ.</span></div>' + activeBadge(settings.enabled) + '</div>',
            '<div class="lexi-form-grid">',
            '<div class="lexi-field is-wide">' + checkboxInline('enabled', 'تفعيل شريط التصنيفات في الرئيسية', settings.enabled) + '</div>',
            textField('title_ar', 'العنوان', settings.title_ar),
            textField('subtitle_ar', 'الوصف المختصر', settings.subtitle_ar),
            selectFieldWrapped('layout_style', 'شكل العرض', settings.layout_style, [
                ['circle_icons', 'دوائر مع أيقونات'],
                ['rounded_cards', 'بطاقات مستديرة'],
                ['compact_chips', 'شرائح صغيرة'],
                ['premium_tiles', 'بطاقات فاخرة']
            ]),
            selectFieldWrapped('open_behavior', 'سلوك الفتح', settings.open_behavior, [
                ['category_page', 'صفحة التصنيف'],
                ['products_listing', 'قائمة المنتجات'],
                ['deep_link', 'رابط عميق']
            ]),
            numberField('auto_scroll_speed', 'سرعة التحريك التلقائي ms', settings.auto_scroll_speed),
            numberField('max_visible_items', 'أقصى عدد ظاهر (1-500)', settings.max_visible_items),
            '<div class="lexi-field is-wide">' + checkboxGroup([
                ['auto_scroll_enabled', 'تحريك تلقائي', settings.auto_scroll_enabled],
                ['show_images', 'إظهار الصور', settings.show_images],
                ['show_names', 'إظهار الأسماء', settings.show_names],
                ['show_product_count', 'إظهار عدد المنتجات', settings.show_product_count]
            ]) + '</div>',
            categoryStripColorFieldV2('background_color', 'لون خلفية الشريط', settings.background_color),
            categoryStripColorFieldV2('text_color', 'لون النص', settings.text_color),
            categoryStripColorFieldV2('accent_color', 'اللون المميز', settings.accent_color),
            categoryStripColorFieldV2('card_background_color', 'لون البطاقة', settings.card_background_color),
            categoryStripColorFieldV2('card_border_color', 'لون حد البطاقة', settings.card_border_color),
            '</div>',
            '<div class="lexi-row-actions">',
            '<button type="button" class="button button-primary" data-action="save-categories-strip-settings"' + pendingAttr('categories-strip:settings') + '>' + pendingText('categories-strip:settings', 'جاري الحفظ...', 'حفظ إعدادات الشريط') + '</button>',
            '</div>',
            '</article>',
        ].join('');
    }

    function renderCategoryStripItemCard(item) {
        const index = state.categoriesStripItems.findIndex((candidate) => Number(candidate.id) === Number(item.id));
        const saveKey = 'categories-strip:item:' + item.id;
        const resetKey = 'categories-strip:reset:' + item.id;
        const moveKey = 'categories-strip:move:' + item.id;
        const visibilityBadge = categoryStripAppVisibilityBadge(item);
        const previewStyle = [
            'background:' + colorToCss(item.strip_background_color, '#ffffff'),
            'border-color:' + colorToCss(item.strip_accent_color, '#dcdcde'),
            'color:' + colorToCss(item.strip_text_color, '#1d2327')
        ].join(';');
        return [
            '<article class="lexi-card lexi-category-strip-card" data-kind="category_strip" data-index="' + index + '" data-id="' + attr(item.id) + '">',
            '<div class="lexi-card-header">',
            '<div><h3 class="lexi-card-title">' + esc(item.display_name || item.name) + '</h3><span class="lexi-card-meta">ID: ' + esc(item.id) + ' · slug: ' + esc(item.slug) + ' · منتجات: ' + esc(item.count) + ' · ترتيب ' + esc(item.sort_order) + '</span></div>',
            activeBadge(item.visible_in_home_strip),
            visibilityBadge,
            '</div>',
            '<div class="lexi-category-strip-preview" style="' + attr(previewStyle) + '">',
            '<span class="lexi-category-strip-icon" style="background:' + attr(colorToCss(item.strip_circle_background_color, '#f8fafc')) + ';">' + (item.strip_icon_url || item.image_url ? '<img src="' + attr(item.strip_icon_url || item.image_url) + '" alt="" loading="lazy">' : dashicon('category')) + '</span>',
            '<strong>' + esc(item.strip_label_ar || item.name) + '</strong>',
            '<small>' + esc(item.count) + ' منتج</small>',
            '</div>',
            '<div class="lexi-form-grid">',
            '<div class="lexi-field is-wide">' + checkboxInline('visible_in_home_strip', 'إظهار هذا التصنيف في شريط الرئيسية', item.visible_in_home_strip) + '</div>',
            textField('strip_label_ar', 'الاسم الظاهر في التطبيق', item.strip_label_ar),
            mediaField('strip_icon_url', 'صورة/أيقونة الشريط', item.strip_icon_url, 'اختيار صورة'),
            numberField('sort_order', 'الترتيب', item.sort_order),
            categoryStripColorFieldV2('strip_background_color', 'لون الخلفية (قديم)', item.strip_background_color),
            categoryStripColorFieldV2('strip_card_background_color', 'لون خلفية البطاقة', item.strip_card_background_color),
            categoryStripColorFieldV2('strip_border_color', 'لون حد البطاقة', item.strip_border_color),
            categoryStripColorFieldV2('strip_circle_background_color', 'لون خلفية الدائرة', item.strip_circle_background_color),
            categoryStripColorFieldV2('strip_accent_color', 'اللون المميز', item.strip_accent_color),
            categoryStripColorFieldV2('strip_text_color', 'لون النص', item.strip_text_color),
            '</div>',
            '<div class="lexi-row-actions">',
            '<button type="button" class="button" data-action="move-category-strip" data-direction="up"' + pendingAttr(moveKey) + '>' + pendingText(moveKey, '...', 'أعلى') + '</button>',
            '<button type="button" class="button" data-action="move-category-strip" data-direction="down"' + pendingAttr(moveKey) + '>' + pendingText(moveKey, '...', 'أسفل') + '</button>',
            '<button type="button" class="button button-primary" data-action="save-category-strip-item"' + pendingAttr(saveKey) + '>' + pendingText(saveKey, 'جاري الحفظ...', 'حفظ التصنيف') + '</button>',
            '<button type="button" class="button" data-action="reset-category-strip-colors"' + pendingAttr(resetKey) + '>' + pendingText(resetKey, 'جاري...', 'إعادة تعيين الألوان') + '</button>',
            '<button type="button" class="button" data-action="preview-category-strip-payload">معاينة JSON</button>',
            '</div>',
            '</article>',
        ].join('');
    }

    function hasCategoryStripImage(item) {
        return String(item.image_url || item.image || '').trim() !== '';
    }

    function categoryStripAppVisibilityBadge(item) {
        if (!bool(item.visible_in_home_strip)) {
            return '<span class="lexi-badge is-muted">لن يظهر: مخفي من الشريط</span>';
        }
        if (!hasCategoryStripImage(item)) {
            return '<span class="lexi-badge is-warning">لن يظهر: لا توجد صورة</span>';
        }
        return '<span class="lexi-badge is-active">سيظهر في التطبيق</span>';
    }

    function filterCategoriesStripItems() {
        const query = String(state.categoriesStripSearch || '').trim().toLowerCase();
        const filter = state.categoriesStripFilter || 'all';
        return state.categoriesStripItems.filter((item) => {
            const visibleOk = filter === 'all' || (filter === 'visible' ? item.visible_in_home_strip : !item.visible_in_home_strip);
            const text = [item.name, item.display_name, item.slug, item.strip_label_ar, String(item.id)].join(' ').toLowerCase();
            return visibleOk && (!query || text.indexOf(query) !== -1);
        });
    }

    function categoryStripItemBody(item) {
        return {
            id: item.id,
            visible_in_home_strip: bool(item.visible_in_home_strip),
            strip_label_ar: item.strip_label_ar || '',
            strip_icon_url: item.strip_icon_url || '',
            strip_background_color: item.strip_background_color || '',
            strip_card_background_color: item.strip_card_background_color || '',
            strip_border_color: item.strip_border_color || '',
            strip_circle_background_color: item.strip_circle_background_color || '',
            strip_accent_color: item.strip_accent_color || '',
            strip_text_color: item.strip_text_color || '',
            sort_order: numberValue(item.sort_order, 0),
        };
    }

    function collectCategoryStripItemFromDom(card, fallbackItem) {
        const body = categoryStripItemBody(fallbackItem || {});
        if (!card) {
            return body;
        }

        card.querySelectorAll('[data-field]').forEach((input) => {
            if (!(input instanceof HTMLInputElement) && !(input instanceof HTMLSelectElement) && !(input instanceof HTMLTextAreaElement)) {
                return;
            }
            const field = input.dataset.field;
            if (!field) {
                return;
            }
            body[field] = readFieldValue(input);
        });

        return {
            id: numberValue(body.id || (fallbackItem && fallbackItem.id), 0),
            visible_in_home_strip: bool(body.visible_in_home_strip),
            strip_label_ar: body.strip_label_ar || '',
            strip_icon_url: body.strip_icon_url || '',
            strip_background_color: body.strip_background_color || '',
            strip_card_background_color: body.strip_card_background_color || '',
            strip_border_color: body.strip_border_color || '',
            strip_circle_background_color: body.strip_circle_background_color || '',
            strip_accent_color: body.strip_accent_color || '',
            strip_text_color: body.strip_text_color || '',
            sort_order: numberValue(body.sort_order, 0),
        };
    }

    function categoryStripItemMatches(saved, expected) {
        if (!saved) return false;
        return bool(saved.visible_in_home_strip) === bool(expected.visible_in_home_strip) &&
            String(saved.strip_label_ar || '') === String(expected.strip_label_ar || '') &&
            String(saved.strip_icon_url || '') === String(expected.strip_icon_url || '') &&
            numberValue(saved.sort_order || saved.strip_sort_order, 0) === numberValue(expected.sort_order, 0) &&
            normalizeColorForCompare(saved.strip_background_color) === normalizeColorForCompare(expected.strip_background_color) &&
            normalizeColorForCompare(saved.strip_card_background_color) === normalizeColorForCompare(expected.strip_card_background_color) &&
            normalizeColorForCompare(saved.strip_border_color) === normalizeColorForCompare(expected.strip_border_color) &&
            normalizeColorForCompare(saved.strip_circle_background_color) === normalizeColorForCompare(expected.strip_circle_background_color) &&
            normalizeColorForCompare(saved.strip_accent_color) === normalizeColorForCompare(expected.strip_accent_color) &&
            normalizeColorForCompare(saved.strip_text_color) === normalizeColorForCompare(expected.strip_text_color);
    }

    function findCategoryStripItemInResponse(response, id) {
        const data = unwrap(response) || {};
        const direct = data.item || data.category || data;
        if (direct && Number(direct.id) === Number(id)) {
            return direct;
        }
        const items = asArray(data.items);
        return items.find((candidate) => Number(candidate.id) === Number(id)) || null;
    }

    function validateCategoryStripColors(source) {
        [
            ['background_color', 'لون خلفية الشريط'],
            ['text_color', 'لون النص'],
            ['accent_color', 'اللون المميز'],
            ['card_background_color', 'لون البطاقة'],
            ['card_border_color', 'لون حد البطاقة'],
            ['strip_background_color', 'لون الخلفية (قديم)'],
            ['strip_card_background_color', 'لون خلفية البطاقة'],
            ['strip_border_color', 'لون حد البطاقة'],
            ['strip_circle_background_color', 'لون خلفية الدائرة'],
            ['strip_accent_color', 'اللون المميز'],
            ['strip_text_color', 'لون النص']
        ].forEach((pair) => {
            if (Object.prototype.hasOwnProperty.call(source, pair[0])) {
                assertValidOptionalColor(source[pair[0]], pair[1]);
            }
        });
    }

    function collectCategoriesStripSettingsFromDom() {
        const settings = normalizeCategoriesStripSettings(state.categoriesStripSettings);
        const card = root.querySelector('[data-kind="categories_strip_settings"]');
        if (!card) {
            return settings;
        }

        card.querySelectorAll('[data-field]').forEach((input) => {
            if (!(input instanceof HTMLInputElement) && !(input instanceof HTMLSelectElement) && !(input instanceof HTMLTextAreaElement)) {
                return;
            }
            settings[input.dataset.field] = readFieldValue(input);
        });

        return normalizeCategoriesStripSettings(settings);
    }

    function validateCategoriesStripSettings(settings) {
        const maxVisible = numberValue(settings.max_visible_items, 0);
        if (maxVisible < 1 || maxVisible > 500) {
            throw new Error('أقصى عدد ظاهر يجب أن يكون بين 1 و 500.');
        }
        const autoSpeed = numberValue(settings.auto_scroll_speed, 0);
        if (autoSpeed < 500 || autoSpeed > 15000) {
            throw new Error('سرعة التحريك التلقائي يجب أن تكون بين 500 و 15000 ms.');
        }
        validateCategoryStripColors(settings);
    }

    async function saveCategoriesStripSettings() {
        let settings;
        try {
            settings = collectCategoriesStripSettingsFromDom();
            validateCategoriesStripSettings(settings);
        } catch (error) {
            toast(friendlyError(error, 'إعدادات شريط التصنيفات غير صالحة.'), true);
            return null;
        }
        state.categoriesStripSettings = settings;
        return commitAndVerify({
            actionKey: 'categories-strip:settings',
            requestFn: () => request('admin/merch/categories-strip/settings', { method: 'PATCH', body: settings }),
            reloadFn: async () => {
                await loadCategoriesStrip();
                return normalizeCategoriesStripSettings(state.categoriesStripSettings);
            },
            verifyFn: (reloaded) => {
                return bool(reloaded.enabled) === bool(settings.enabled) &&
                    reloaded.title_ar === settings.title_ar &&
                    reloaded.subtitle_ar === settings.subtitle_ar &&
                    reloaded.layout_style === settings.layout_style &&
                    reloaded.open_behavior === settings.open_behavior &&
                    numberValue(reloaded.auto_scroll_speed, 0) === numberValue(settings.auto_scroll_speed, 0) &&
                    numberValue(reloaded.max_visible_items, 0) === numberValue(settings.max_visible_items, 0) &&
                    bool(reloaded.auto_scroll_enabled) === bool(settings.auto_scroll_enabled) &&
                    bool(reloaded.show_images) === bool(settings.show_images) &&
                    bool(reloaded.show_names) === bool(settings.show_names) &&
                    bool(reloaded.show_product_count) === bool(settings.show_product_count) &&
                    normalizeColorForCompare(reloaded.background_color) === normalizeColorForCompare(settings.background_color) &&
                    normalizeColorForCompare(reloaded.text_color) === normalizeColorForCompare(settings.text_color) &&
                    normalizeColorForCompare(reloaded.accent_color) === normalizeColorForCompare(settings.accent_color) &&
                    normalizeColorForCompare(reloaded.card_background_color) === normalizeColorForCompare(settings.card_background_color) &&
                    normalizeColorForCompare(reloaded.card_border_color) === normalizeColorForCompare(settings.card_border_color);
            },
            successMessage: 'تم حفظ إعدادات شريط التصنيفات وتحديث نسخة الرئيسية.',
            failureMessage: 'تعذر حفظ إعدادات شريط التصنيفات.'
        });
    }

    async function saveCategoryStripItem(index) {
        const item = state.categoriesStripItems[index];
        if (!item || !item.id) return;
        const card = root.querySelector('[data-kind="category_strip"][data-id="' + String(item.id) + '"]');
        const body = collectCategoryStripItemFromDom(card, item);
        validateCategoryStripColors(body);
        state.categoriesStripItems[index] = Object.assign({}, item, body);
        return commitAndVerify({
            actionKey: 'categories-strip:item:' + item.id,
            requestFn: () => request('admin/merch/categories-strip/items/' + item.id, { method: 'PATCH', body }),
            reloadFn: async () => {
                await loadCategoriesStrip();
                return state.categoriesStripItems;
            },
            verifyFn: (items, response) => {
                const responseItem = findCategoryStripItemInResponse(response, item.id);
                if (categoryStripItemMatches(responseItem, body)) {
                    return true;
                }
                const saved = items.find((candidate) => Number(candidate.id) === Number(item.id));
                return categoryStripItemMatches(saved, body);
            },
            successMessage: 'تم حفظ إعدادات التصنيف وتحديث التطبيق.',
            failureMessage: 'تعذر حفظ إعدادات التصنيف.'
        });
    }

    function setAllCategoryStripVisibility(visible) {
        state.categoriesStripItems = state.categoriesStripItems.map((item) => Object.assign({}, item, {
            visible_in_home_strip: !!visible,
        }));
        if (visible) {
            state.categoriesStripSettings = normalizeCategoriesStripSettings(state.categoriesStripSettings);
            state.categoriesStripSettings.max_visible_items = Math.max(
                numberValue(state.categoriesStripSettings.max_visible_items, 0),
                state.categoriesStripItems.length
            );
        }
        render();
        toast(visible ? 'تم تحديد كل التصنيفات كظاهرة. اضغط حفظ الكل لتثبيت التغيير.' : 'تم تحديد كل التصنيفات كمخفية. اضغط حفظ الكل لتثبيت التغيير.');
    }

    async function saveAllCategoryStripItems() {
        const items = state.categoriesStripItems.map(categoryStripItemBody);
        if (!items.length) {
            toast('لا توجد تصنيفات لحفظها.', true);
            return;
        }
        items.forEach(validateCategoryStripColors);
        const expectedVisibility = new Map(items.map((item) => [Number(item.id), bool(item.visible_in_home_strip)]));
        const settings = normalizeCategoriesStripSettings(state.categoriesStripSettings);
        const shouldSaveSettings = numberValue(settings.max_visible_items, 0) < items.length &&
            items.every((item) => bool(item.visible_in_home_strip));
        return commitAndVerify({
            actionKey: 'categories-strip:bulk',
            requestFn: async () => {
                if (shouldSaveSettings) {
                    settings.max_visible_items = items.length;
                    await request('admin/merch/categories-strip/settings', { method: 'PATCH', body: settings });
                }
                return request('admin/merch/categories-strip/items', { method: 'PATCH', body: { items } });
            },
            reloadFn: async () => {
                await loadCategoriesStrip();
                return state.categoriesStripItems;
            },
            verifyFn: (reloadedItems) => {
                const reloadedVisibility = new Map(asArray(reloadedItems).map((item) => [Number(item.id), bool(item.visible_in_home_strip)]));
                return items.every((item) => reloadedVisibility.get(Number(item.id)) === expectedVisibility.get(Number(item.id)));
            },
            successMessage: 'تم حفظ كل التصنيفات وتحديث نسخة الرئيسية.',
            failureMessage: 'تعذر حفظ التصنيفات دفعة واحدة.'
        });
    }

    async function resetCategoryStripColors(index) {
        const item = state.categoriesStripItems[index];
        if (!item || !item.id || !confirmAction('هل تريد إعادة ألوان هذا التصنيف للقيم الافتراضية؟')) return;
        return commitAndVerify({
            actionKey: 'categories-strip:reset:' + item.id,
            requestFn: () => request('admin/merch/categories-strip/items/' + item.id + '/reset-colors', { method: 'POST' }),
            reloadFn: async () => {
                await loadCategoriesStrip();
                return state.categoriesStripItems;
            },
            verifyFn: (items) => {
                const saved = items.find((candidate) => Number(candidate.id) === Number(item.id));
                return !!saved;
            },
            successMessage: 'تمت إعادة تعيين ألوان التصنيف.',
            failureMessage: 'تعذر إعادة تعيين ألوان التصنيف.'
        });
    }

    async function reorderCategoriesStrip(index, direction) {
        const current = state.categoriesStripItems[index];
        if (!current) return;
        const targetIndex = direction === 'up' ? index - 1 : index + 1;
        if (targetIndex < 0 || targetIndex >= state.categoriesStripItems.length) return;
        const reordered = state.categoriesStripItems.slice();
        const moved = reordered.splice(index, 1)[0];
        reordered.splice(targetIndex, 0, moved);
        const ids = reordered.map((item) => item.id);
        return commitAndVerify({
            actionKey: 'categories-strip:move:' + current.id,
            requestFn: () => request('admin/merch/categories-strip/reorder', { method: 'POST', body: { ids } }),
            reloadFn: async () => {
                await loadCategoriesStrip();
                return state.categoriesStripItems;
            },
            verifyFn: (items) => {
                const reloadedIds = items.map((item) => Number(item.id));
                return ids.every((id, orderIndex) => Number(id) === Number(reloadedIds[orderIndex]));
            },
            successMessage: 'تم حفظ ترتيب التصنيفات.',
            failureMessage: 'تعذر حفظ ترتيب التصنيفات.'
        });
    }

    async function loadDiscoveryTabs() {
        const payload = await request('admin/merch/discovery-tabs');
        state.discoveryTabs = unwrapItems(payload).map(normalizeDiscoveryTab);
    }

    function normalizeDiscoveryTab(item) {
        return {
            id: numberValue(item.id, 0),
            key: item.key || '',
            title_ar: item.title_ar || '',
            source: item.source || 'manual_products',
            icon_key: item.icon_key || '',
            icon_url: item.icon_url || '',
            background_color: item.background_color || '',
            accent_color: item.accent_color || '',
            products_count: numberValue(item.products_count || (Array.isArray(item.product_ids) ? item.product_ids.length : 0), 0),
            limit: numberValue(item.limit, 12),
            sort_order: numberValue(item.sort_order, 0),
            is_active: bool(item.is_active !== undefined ? item.is_active : true),
        };
    }

    function renderDiscoveryPanel() {
        return [
            renderToolbar('اكتشف أفضل اختياراتنا', 'هذه التبويبات تظهر في التطبيق كدوائر تحت قسم العلامات التجارية، والمنتجات لا تظهر في الرئيسية.', '<button type="button" class="button button-primary" data-action="add-discovery-tab">' + dashicon('plus') + 'تبويب جديد</button>'),
            state.discoveryTabs.length ? '<div class="lexi-grid">' + state.discoveryTabs.map(renderDiscoveryCard).join('') + '</div>' : '<div class="lexi-empty">لا توجد تبويبات أفضل الاختيارات.</div>',
        ].join('');
    }

    function renderDiscoveryCard(tab, index) {
        const bg = colorToCss(tab.background_color, '#eaf7ff');
        const accent = colorToCss(tab.accent_color, '#2271b1');
        const products = state.discoveryItems[tab.id] || [];
        const search = searchState(tab.id);
        const isManual = tab.source !== 'auto_new_arrivals';
        const saveKey = 'discovery:save:' + (tab.id || index);
        const deleteKey = 'discovery:delete:' + (tab.id || index);

        return [
            '<article class="lexi-card" data-kind="discovery" data-index="' + index + '" data-tab-id="' + attr(tab.id) + '">',
            '<div class="lexi-card-header">',
            '<div><h3 class="lexi-card-title">' + esc(tab.title_ar || 'تبويب بدون عنوان') + '</h3><span class="lexi-card-meta">' + esc(tab.key || '') + ' · ترتيب ' + esc(tab.sort_order) + '</span></div>',
            activeBadge(tab.is_active),
            '</div>',
            '<div class="lexi-tab-preview" style="background:' + attr(bg) + '; border-color:' + attr(accent) + '; color:' + attr(accent) + ';">' + discoveryIcon(tab) + '<strong>' + esc(tab.title_ar || 'تبويب') + '</strong></div>',
            '<div class="lexi-form-grid">',
            textField('title_ar', 'العنوان العربي', tab.title_ar),
            textField('key', 'Key', tab.key),
            selectFieldWrapped('source', 'المصدر', tab.source, discoverySources),
            selectFieldWrapped('icon_key', 'الأيقونة', tab.icon_key, iconKeys),
            mediaField('icon_url', 'رابط أيقونة مخصصة', tab.icon_url, 'اختيار أيقونة'),
            numberField('limit', 'حد المنتجات', tab.limit),
            categoryStripColorFieldV2('background_color', 'لون الخلفية ARGB', tab.background_color),
            categoryStripColorFieldV2('accent_color', 'لون الأيقونة ARGB', tab.accent_color),
            numberField('sort_order', 'الترتيب', tab.sort_order),
            '<div class="lexi-field">' + checkboxInline('is_active', 'مفعل', tab.is_active) + '</div>',
            '</div>',
            '<div class="lexi-row-actions">',
            '<button type="button" class="button button-primary" data-action="save-discovery-tab"' + pendingAttr(saveKey) + '>' + pendingText(saveKey, 'جاري الحفظ...', 'حفظ') + '</button>',
            isManual && tab.id ? '<button type="button" class="button" data-action="load-discovery-items">عرض المنتجات</button>' : '',
            '<button type="button" class="button button-link-delete" data-action="delete-discovery-tab"' + pendingAttr(deleteKey) + '>' + pendingText(deleteKey, 'جاري الحذف...', 'حذف') + '</button>',
            '</div>',
            isManual && tab.id ? renderDiscoveryProducts(tab, products, search) : '<p class="lexi-card-meta">هذا التبويب تلقائي ويجلب أحدث منتجات WooCommerce المنشورة.</p>',
            '</article>',
        ].join('');
    }

    function renderDiscoveryProducts(tab, products, search) {
        const searchResults = asArray(search.items);
        const showSearchBox = search.loading || searchResults.length > 0 || (search.searched && search.query.length >= 2);

        return [
            '<div class="lexi-field is-wide" style="margin-top:14px;">',
            '<label>إضافة منتجات يدوية</label>',
            '<input type="text" data-action="search-products" data-tab-id="' + attr(tab.id) + '" value="' + attr(search.query) + '" placeholder="ابحث باسم المنتج أو SKU">',
            '<div class="lexi-search-results' + (showSearchBox ? ' is-open' : '') + '">',
            search.loading ? '<div class="lexi-empty">جاري البحث...</div>' : '',
            (!search.loading && search.searched && search.query.length >= 2 && !searchResults.length) ? '<div class="lexi-empty">لا توجد نتائج مطابقة.</div>' : '',
            searchResults.map((product) => {
                const addKey = 'discovery-item:add:' + tab.id + ':' + product.id;
                return [
                    '<button type="button" class="lexi-search-item" data-action="add-product-to-tab" data-tab-id="' + attr(tab.id) + '" data-product-id="' + attr(product.id) + '"' + pendingAttr(addKey) + '>',
                    productThumb(product),
                    '<span><strong class="lexi-product-name">' + esc(product.name || product.title || 'منتج') + '</strong><span class="lexi-product-meta">' + esc(productMeta(product)) + '</span></span>',
                    '<span class="dashicons dashicons-plus-alt2" aria-hidden="true"></span>',
                    '</button>'
                ].join('');
            }).join(''),
            '</div>',
            '</div>',
            '<div class="lexi-product-list">',
            products.length ? products.map((product, productIndex) => {
                const moveKey = 'discovery-item:move:' + tab.id + ':' + product.id;
                const removeKey = 'discovery-item:remove:' + tab.id + ':' + product.id;
                const isMovePending = isPendingAction(moveKey);
                const movePendingAttr = isMovePending ? ' disabled aria-busy="true"' : '';
                const upDisabled = productIndex === 0 ? ' disabled' : movePendingAttr;
                const downDisabled = productIndex === products.length - 1 ? ' disabled' : movePendingAttr;

                return [
                    '<div class="lexi-product-item">',
                    productThumb(product),
                    '<div><div class="lexi-product-name">' + esc(product.name || product.title || 'منتج') + '</div><div class="lexi-product-meta">' + esc(productMeta(product)) + '</div></div>',
                    '<div class="lexi-admin-actions">',
                    '<button type="button" class="button button-small" data-action="move-product-in-tab" data-direction="up" data-tab-id="' + attr(tab.id) + '" data-product-id="' + attr(product.id) + '"' + upDisabled + '>' + pendingText(moveKey, '...', 'أعلى') + '</button>',
                    '<button type="button" class="button button-small" data-action="move-product-in-tab" data-direction="down" data-tab-id="' + attr(tab.id) + '" data-product-id="' + attr(product.id) + '"' + downDisabled + '>' + pendingText(moveKey, '...', 'أسفل') + '</button>',
                    '<button type="button" class="button button-small button-link-delete" data-action="remove-product-from-tab" data-tab-id="' + attr(tab.id) + '" data-product-id="' + attr(product.id) + '"' + pendingAttr(removeKey) + '>' + pendingText(removeKey, 'جاري...', 'إزالة') + '</button>',
                    '</div>',
                    '</div>'
                ].join('');
            }).join('') : '<div class="lexi-empty">لا توجد منتجات يدوية داخل هذا التبويب.</div>',
            '</div>',
        ].join('');
    }

    async function saveDiscoveryTab(index) {
        const tab = state.discoveryTabs[index];
        if (!tab) return;

        const card = root.querySelector('[data-kind="discovery"][data-index="' + index + '"]');
        if (card) {
            const titleInput = card.querySelector('[data-field="title_ar"]');
            const keyInput = card.querySelector('[data-field="key"]');
            const sourceSelect = card.querySelector('[data-field="source"]');
            const iconKeySelect = card.querySelector('[data-field="icon_key"]');
            const iconUrlInput = card.querySelector('[data-field="icon_url"]');
            const limitInput = card.querySelector('[data-field="limit"]');
            const bgInput = card.querySelector('[data-field="background_color"]');
            const accentInput = card.querySelector('[data-field="accent_color"]');
            const sortInput = card.querySelector('[data-field="sort_order"]');
            const activeInput = card.querySelector('[data-field="is_active"]');

            if (titleInput) tab.title_ar = titleInput.value;
            if (keyInput) tab.key = keyInput.value;
            if (sourceSelect) tab.source = sourceSelect.value;
            if (iconKeySelect) tab.icon_key = iconKeySelect.value;
            if (iconUrlInput) tab.icon_url = iconUrlInput.value;
            if (limitInput) tab.limit = numberValue(limitInput.value, 12);
            if (bgInput) tab.background_color = bgInput.value;
            if (accentInput) tab.accent_color = accentInput.value;
            if (sortInput) tab.sort_order = numberValue(sortInput.value, 0);
            if (activeInput) tab.is_active = activeInput.checked;
        }

        if (!tab.title_ar.trim()) {
            toast('عنوان التبويب مطلوب.', true);
            return;
        }
        try {
            assertValidOptionalColor(tab.background_color, 'لون خلفية التبويب');
            assertValidOptionalColor(tab.accent_color, 'لون تمييز التبويب');
        } catch (error) {
            toast(friendlyError(error, 'لون التبويب غير صالح.'), true);
            return;
        }

        const body = {
            key: tab.key.trim(),
            title_ar: tab.title_ar.trim(),
            source: tab.source,
            icon_key: tab.icon_key,
            icon_url: tab.icon_url.trim(),
            background_color: cssToArgb(tab.background_color, ''),
            accent_color: cssToArgb(tab.accent_color, ''),
            limit: numberValue(tab.limit, 12),
            sort_order: numberValue(tab.sort_order, 0),
            is_active: bool(tab.is_active),
        };

        const isNew = !tab.id;
        const actionKey = 'discovery:save:' + (tab.id || index);

        return commitAndVerify({
            actionKey,
            requestFn: () => request(isNew ? 'admin/merch/discovery-tabs' : 'admin/merch/discovery-tabs/' + tab.id, {
                method: isNew ? 'POST' : 'PATCH',
                body,
            }),
            reloadFn: async () => {
                await loadDiscoveryTabs();
                return state.discoveryTabs;
            },
            verifyFn: (reloaded, response) => {
                const responseData = unwrap(response) || {};
                const savedId = numberValue(responseData.id || tab.id, 0);
                const savedTab = reloaded.find((item) => (
                    savedId > 0 ? Number(item.id) === savedId : item.key === body.key
                ));
                if (!savedTab) {
                    return false;
                }
                assertSavedColorMatches(body.background_color, savedTab.background_color, 'لون خلفية التبويب');
                assertSavedColorMatches(body.accent_color, savedTab.accent_color, 'لون تمييز التبويب');
                return true;
            },
            successMessage: 'تم حفظ تبويب أفضل الاختيارات بنجاح وتحديث كاش الصفحة الرئيسية.',
            failureMessage: 'تعذر حفظ التبويب حالياً.'
        });
    }

    async function loadDiscoveryItems(tabId, options = {}) {
        const cleanTabId = numberValue(tabId, 0);
        if (cleanTabId <= 0) {
            throw new Error('رقم التبويب غير صالح.');
        }
        try {
            const payload = await request('admin/merch/discovery-tabs/' + cleanTabId + '/items');
            const items = unwrapItems(payload);
            state.discoveryItems[cleanTabId] = items;
            if (!options.skipRender) {
                render();
            }
            return items;
        } catch (error) {
            if (!options.silentError) {
                toast(friendlyError(error, 'تعذر تحميل منتجات التبويب حالياً.'), true);
            }
            throw error;
        }
    }

    let searchTimer = null;
    function scheduleProductSearch(tabId, query) {
        window.clearTimeout(searchTimer);
        searchTimer = window.setTimeout(async () => {
            if (!query || query.trim().length < 2) {
                state.productSearch[tabId] = { query: query || '', items: [], loading: false, searched: false };
                updateSearchResultsDOM(tabId, state.productSearch[tabId]);
                return;
            }
            state.productSearch[tabId] = { query: query.trim(), items: [], loading: true, searched: false };
            updateSearchResultsDOM(tabId, state.productSearch[tabId]);
            try {
                const payload = await request('products?search=' + encodeURIComponent(query.trim()) + '&per_page=10');
                state.productSearch[tabId] = { query: query.trim(), items: unwrapItems(payload), loading: false, searched: true };
                updateSearchResultsDOM(tabId, state.productSearch[tabId]);
            } catch (error) {
                state.productSearch[tabId] = { query: query.trim(), items: [], loading: false, searched: true };
                updateSearchResultsDOM(tabId, state.productSearch[tabId]);
                toast(friendlyError(error, 'تعذر البحث عن المنتجات حالياً.'), true);
            }
        }, 300);
    }

    async function addProductToTab(tabId, productId) {
        const cleanTabId = numberValue(tabId, 0);
        const cleanProductId = numberValue(productId, 0);
        if (cleanTabId <= 0 || cleanProductId <= 0) {
            toast('رقم التبويب أو المنتج غير صالح.', true);
            return;
        }

        const existing = asArray(state.discoveryItems[cleanTabId]);
        if (existing.some((item) => Number(item.id) === cleanProductId)) {
            toast('هذا المنتج مضاف مسبقاً.');
            return;
        }

        const actionKey = 'discovery-item:add:' + cleanTabId + ':' + cleanProductId;

        return commitAndVerify({
            actionKey,
            requestFn: () => request('admin/merch/discovery-tabs/' + cleanTabId + '/items', {
                method: 'POST',
                body: { product_id: cleanProductId },
            }),
            reloadFn: async () => {
                state.productSearch[cleanTabId] = { query: '', items: [], loading: false, searched: false };
                return loadDiscoveryItems(cleanTabId, { skipRender: true });
            },
            verifyFn: (reloaded) => {
                return reloaded.some((item) => Number(item.id) === cleanProductId);
            },
            successMessage: 'تمت إضافة المنتج للتبويب بنجاح.',
            failureMessage: 'تعذر إضافة المنتج حالياً.'
        });
    }

    async function moveProductInTab(tabId, productId, direction) {
        const cleanTabId = numberValue(tabId, 0);
        const cleanProductId = numberValue(productId, 0);
        if (cleanTabId <= 0 || cleanProductId <= 0) {
            toast('رقم التبويب أو المنتج غير صالح.', true);
            return;
        }
        const actionKey = 'discovery-item:move:' + cleanTabId + ':' + cleanProductId;
        if (isPendingAction(actionKey)) {
            return;
        }

        const products = asArray(state.discoveryItems[cleanTabId]).slice();
        const index = products.findIndex((item) => Number(item.id) === cleanProductId);
        const targetIndex = direction === 'up' ? index - 1 : index + 1;
        if (index < 0 || targetIndex < 0 || targetIndex >= products.length) {
            return;
        }

        const moved = products[index];
        products[index] = products[targetIndex];
        products[targetIndex] = moved;
        
        state.discoveryItems[cleanTabId] = products;
        render();

        const expectedIds = products.map((product) => Number(product.id));

        return commitAndVerify({
            actionKey,
            requestFn: () => request('admin/merch/discovery-tabs/' + cleanTabId + '/items/reorder', {
                method: 'POST',
                body: { product_ids: expectedIds },
            }),
            reloadFn: async () => {
                return loadDiscoveryItems(cleanTabId, { skipRender: true });
            },
            verifyFn: (reloaded) => {
                const actualIds = reloaded.map((product) => Number(product.id));
                return expectedIds.join(',') === actualIds.join(',');
            },
            successMessage: 'تم تحديث ترتيب المنتجات بنجاح.',
            failureMessage: 'تعذر ترتيب المنتجات حالياً.',
            rollbackFn: async () => {
                await loadDiscoveryItems(cleanTabId).catch(() => {});
            }
        });
    }

    async function removeProductFromTab(tabId, productId) {
        const cleanTabId = numberValue(tabId, 0);
        const cleanProductId = numberValue(productId, 0);
        if (cleanTabId <= 0 || cleanProductId <= 0) {
            toast('رقم التبويب أو المنتج غير صالح.', true);
            return;
        }

        const ok = await confirmAction('هل تريد إزالة هذا المنتج من التبويب؟');
        if (!ok) {
            return;
        }

        const actionKey = 'discovery-item:remove:' + cleanTabId + ':' + cleanProductId;
        const originalItems = asArray(state.discoveryItems[cleanTabId]).slice();

        state.discoveryItems[cleanTabId] = originalItems.filter((item) => Number(item.id) !== cleanProductId);
        render();

        return commitAndVerify({
            actionKey,
            requestFn: () => request('admin/merch/discovery-tabs/' + cleanTabId + '/items/' + cleanProductId, { method: 'DELETE' }),
            reloadFn: async () => {
                return loadDiscoveryItems(cleanTabId, { skipRender: true });
            },
            verifyFn: (reloaded) => {
                return !reloaded.some((item) => Number(item.id) === cleanProductId);
            },
            successMessage: 'تمت إزالة المنتج من التبويب بنجاح.',
            failureMessage: 'تعذر إزالة المنتج حالياً.',
            rollbackFn: async () => {
                state.discoveryItems[cleanTabId] = originalItems;
                await loadDiscoveryItems(cleanTabId).catch(() => {});
            }
        });
    }

    async function loadQuickOffers({ cacheBust = false } = {}) {
        const suffix = cacheBust ? '?_ts=' + Date.now() : '';
        const payload = await request('quick-offers/admin' + suffix, {
            headers: cacheBust ? {
                'Cache-Control': 'no-cache',
                'Pragma': 'no-cache',
            } : {},
        });
        const data = unwrap(payload) || {};
        state.quickOffers = asArray(data.offers || payload.offers).map(normalizeQuickOffer);
        return state.quickOffers;
    }

    async function loadPublicQuickOffers({ cacheBust = false } = {}) {
        const suffix = cacheBust ? '?_ts=' + Date.now() : '';
        const payload = await request('quick-offers' + suffix, {
            headers: cacheBust ? {
                'Cache-Control': 'no-cache',
                'Pragma': 'no-cache',
            } : {},
        });
        const data = unwrap(payload) || {};
        return asArray(data.offers || payload.offers).map(normalizeQuickOffer);
    }

    function normalizeQuickOffer(item) {
        const startsAt = item.starts_at || (item.starts_at_ts ? Number(item.starts_at_ts) * 1000 : '');
        const endsAt = item.ends_at || (item.ends_at_ts ? Number(item.ends_at_ts) * 1000 : '');
        return {
            id: item.id ? String(item.id) : '',
            product_id: item.product_id ? String(item.product_id) : '',
            product_name: item.product_name || '',
            product_sku: item.product_sku || '',
            image_url: item.image_url || '',
            regular_price: item.regular_price || '0',
            sale_price: item.sale_price || '0',
            discount_type: item.discount_type || 'fixed',
            discount_value: item.discount_value || '0',
            duration_minutes: numberValue(item.duration_minutes, 1440),
            starts_at: toDateTimeLocalInput(startsAt),
            ends_at: toDateTimeLocalInput(endsAt),
            is_active: bool(item.is_active),
            status: item.status || 'draft',
            priority: numberValue(item.priority, 0),
            stock_scope: item.stock_scope || 'all',
            max_quantity_per_user: item.max_quantity_per_user !== undefined && item.max_quantity_per_user !== null ? String(item.max_quantity_per_user) : '',
            source: item.source || 'admin_app'
        };
    }

    async function loadFirebaseSettings() {
        const payload = await request('admin/notifications/firebase-settings');
        state.firebaseSettings = unwrap(payload);
    }

    async function loadNotificationDeviceStats() {
        const payload = await request('admin/notifications/device-stats');
        state.notificationDeviceStats = unwrap(payload);
    }

    async function loadCampaigns(page = 1) {
        state.campaignsPage = page;
        const payload = await request('admin/notifications/campaigns?page=' + page + '&per_page=' + state.campaignsPerPage);
        const data = unwrap(payload) || {};
        state.campaigns = asArray(data.items || payload.items);
        state.campaignsTotal = numberValue(data.total || payload.total, 0);
    }

    async function deleteCampaign(id) {
        if (!id) return;
        const ok = await confirmAction('هل تريد حذف هذه الحملة نهائياً؟');
        if (!ok) return;

        const actionKey = 'campaign:delete:' + id;
        return commitAndVerify({
            actionKey,
            requestFn: () => request('admin/notifications/campaigns/' + id, { method: 'DELETE' }),
            reloadFn: async () => {
                await loadCampaigns(state.campaignsPage);
                return state.campaigns;
            },
            verifyFn: (reloaded) => {
                return !reloaded.some((camp) => String(camp.id) === String(id));
            },
            successMessage: 'تم حذف حملة الإشعار بنجاح.',
            failureMessage: 'تعذر حذف حملة الإشعار.'
        });
    }

    function renderQuickOffersPanel() {
        return [
            renderToolbar('العروض السريعة', 'إدارة وتفعيل عروض الفلاش والخصومات محددة الوقت للمنتجات.', '<button type="button" class="button button-primary" data-action="add-quick-offer">' + dashicon('plus') + 'عرض سريع جديد</button>'),
            state.quickOffers.length ? '<div class="lexi-grid">' + state.quickOffers.map(renderQuickOfferCard).join('') + '</div>' : '<div class="lexi-empty">لا توجد عروض سريعة حالياً.</div>',
        ].join('');
    }

    function renderQuickOfferCard(offer, index) {
        const search = searchState('offer_' + index);
        const searchResults = asArray(search.items);
        const showSearchBox = search.loading || searchResults.length > 0 || (search.searched && search.query.length >= 2);
        
        let statusClass = 'is-muted';
        let statusLabel = 'مسودة';
        if (offer.status === 'active') {
            statusClass = 'is-active';
            statusLabel = 'نشط';
        } else if (offer.status === 'cancelled') {
            statusClass = 'is-danger';
            statusLabel = 'ملغى';
        } else if (offer.status === 'expired') {
            statusClass = 'is-warning';
            statusLabel = 'منتهي';
        }

        const statusBadge = '<span class="lexi-badge ' + statusClass + '">' + statusLabel + '</span>';

        return [
            '<article class="lexi-card" data-kind="quick_offer" data-index="' + index + '" data-offer-id="' + attr(offer.id) + '">',
            '<div class="lexi-card-header">',
            '<div><h3 class="lexi-card-title">' + esc(offer.product_name || 'عرض جديد') + '</h3>',
            '<span class="lexi-card-meta">ID: ' + esc(offer.id || 'جديد') + ' · المنتج: ' + esc(offer.product_id || 'لم يحدد') + '</span></div>',
            statusBadge,
            '</div>',
            '<div class="lexi-preview lexi-brand-logo-preview">' + imagePreview(offer.image_url, 'لا توجد صورة للمنتج') + '</div>',
            
            '<div class="lexi-form-grid">',
            '<div class="lexi-field is-wide">',
            '<label>البحث عن منتج WooCommerce وتحديده</label>',
            '<input type="text" data-action="search-offer-product" data-index="' + index + '" value="' + attr(search.query) + '" placeholder="ابحث باسم المنتج أو SKU لتعبئة البيانات تلقائياً...">',
            '<div class="lexi-search-results' + (showSearchBox ? ' is-open' : '') + '">',
            search.loading ? '<div class="lexi-empty">جاري البحث...</div>' : '',
            (!search.loading && search.searched && search.query.length >= 2 && !searchResults.length) ? '<div class="lexi-empty">لا توجد نتائج مطابقة.</div>' : '',
            searchResults.map((product) => [
                '<button type="button" class="lexi-search-item" data-action="select-offer-product" data-index="' + index + '" data-product-json="' + attr(JSON.stringify(product)) + '">',
                productThumb(product),
                '<span><strong class="lexi-product-name">' + esc(product.name || product.title || 'منتج') + '</strong><span class="lexi-product-meta">' + esc(productMeta(product)) + '</span></span>',
                '<span class="dashicons dashicons-yes-alt" aria-hidden="true"></span>',
                '</button>',
            ].join('')).join(''),
            '</div>',
            '</div>',

            textField('product_id', 'رقم المنتج (Product ID)', offer.product_id, 'number'),
            textField('product_sku', 'SKU المنتج', offer.product_sku),
            textField('product_name', 'اسم المنتج', offer.product_name),
            mediaField('image_url', 'رابط الصورة', offer.image_url, 'اختر صورة'),
            
            textField('regular_price', 'السعر الأصلي', offer.regular_price, 'number'),
            textField('sale_price', 'سعر العرض (إلزامي)', offer.sale_price, 'number'),
            
            selectFieldWrapped('discount_type', 'نوع الخصم', offer.discount_type, [['fixed', 'خصم مبلغ ثابت'], ['percentage', 'خصم نسبة مئوية']]),
            textField('discount_value', 'قيمة الخصم', offer.discount_value, 'number'),
            
            !offer.id ? selectFieldWrapped('duration_minutes', 'مدة العرض', String(offer.duration_minutes || 1440), [
                ['30', '30 دقيقة'],
                ['60', 'ساعة واحدة'],
                ['180', '3 ساعات'],
                ['360', '6 ساعات'],
                ['720', '12 ساعة'],
                ['1440', '24 ساعة'],
            ]) : '',
            offer.id ? textField('starts_at', 'تاريخ البدء (حسب توقيت جهازك)', offer.starts_at, 'datetime-local') : '',
            offer.id ? textField('ends_at', 'تاريخ الانتهاء (حسب توقيت جهازك)', offer.ends_at, 'datetime-local') : '',
            
            textField('priority', 'الأولوية (الترتيب)', offer.priority, 'number'),
            selectFieldWrapped('stock_scope', 'نطاق المخزون', offer.stock_scope, [['all', 'الكل'], ['instock', 'المتوفر فقط']]),
            
            textField('max_quantity_per_user', 'أقصى كمية لكل مستخدم (اختياري)', offer.max_quantity_per_user, 'number'),
            '</div>',
            
            '<div class="lexi-row-actions">',
            offer.id && offer.status !== 'cancelled' && offer.status !== 'expired' && offer.status !== 'active' ? '<button type="button" class="button button-primary" data-action="activate-quick-offer"' + pendingAttr('quick-offer:activate:' + offer.id) + '>' + dashicon('yes') + pendingText('quick-offer:activate:' + offer.id, 'جاري التفعيل...', 'تفعيل العرض') + '</button>' : '',
            offer.id && offer.status === 'active' ? '<button type="button" class="button button-warning" data-action="cancel-quick-offer"' + pendingAttr('quick-offer:cancel:' + offer.id) + '>' + dashicon('dismiss') + pendingText('quick-offer:cancel:' + offer.id, 'جاري الإلغاء...', 'إلغاء العرض') + '</button>' : '',
            '<button type="button" class="button button-primary" data-action="save-quick-offer"' + pendingAttr('quick-offer:save:' + (offer.id || index)) + '>' + dashicon('saved') + pendingText('quick-offer:save:' + (offer.id || index), 'جاري الحفظ...', 'حفظ العرض') + '</button>',
            '<button type="button" class="button button-link-delete" data-action="delete-quick-offer"' + pendingAttr('quick-offer:delete:' + (offer.id || index)) + '>' + pendingText('quick-offer:delete:' + (offer.id || index), 'جاري الحذف...', 'حذف') + '</button>',
            '</div>',
            '</article>',
        ].join('');
    }

    function selectOfferProduct(index, product) {
        if (!state.quickOffers[index]) return;
        const offer = state.quickOffers[index];
        offer.product_id = String(product.id);
        offer.product_name = product.name || product.title || '';
        offer.product_sku = product.sku || product.SKU || '';
        offer.image_url = productImage(product);
        offer.regular_price = String(product.regular_price || product.price || '0');
        
        if (Number(offer.sale_price) > 0) {
            const reg = Number(offer.regular_price);
            const sale = Number(offer.sale_price);
            if (reg > sale) {
                if (offer.discount_type === 'percentage') {
                    offer.discount_value = String(Math.round(((reg - sale) / reg) * 100));
                } else {
                    offer.discount_value = String(reg - sale);
                }
            }
        } else {
            recalculateOfferPrices(offer);
        }
        
        state.productSearch['offer_' + index] = { query: '', items: [], loading: false, searched: false };
        render();
    }

    function recalculateOfferPrices(offer) {
        const reg = Number(offer.regular_price);
        const val = Number(offer.discount_value);
        if (reg <= 0 || val <= 0) return;
        
        if (offer.discount_type === 'percentage') {
            offer.sale_price = String(Math.max(1, Math.round(reg - (reg * val / 100))));
        } else {
            offer.sale_price = String(Math.max(1, Math.round(reg - val)));
        }
    }

    /**
     * Turn what the admin typed (id, share link, /categories/ID/products or a
     * store category URL) into a category id using the loaded categories.
     */
    function resolveNotificationCategoryId(input) {
        const value = String(input || '').trim();
        if (!value) {
            return 0;
        }
        if (/^\d+$/.test(value)) {
            return Number(value);
        }
        let path = value;
        try {
            path = new URL(value, window.location.origin).pathname;
        } catch (e) {
            path = value;
        }
        let match = path.match(/\/s\/c\/(\d+)/i) || path.match(/\/categories\/(\d+)/i);
        if (match) {
            return Number(match[1]);
        }
        match = path.match(/\/product-category\/([^?#]+)/i);
        if (match) {
            const parts = match[1].split('/').filter(Boolean);
            const last = parts.length ? parts[parts.length - 1] : '';
            let slug = last;
            try {
                slug = decodeURIComponent(last);
            } catch (e) {
                slug = last;
            }
            slug = slug.toLowerCase();
            const found = (state.categoriesStripItems || []).find((item) => {
                let itemSlug = String(item.slug || '');
                try {
                    itemSlug = decodeURIComponent(itemSlug);
                } catch (e) {
                    // keep raw slug
                }
                return itemSlug.toLowerCase() === slug;
            });
            return found ? Number(found.id) : 0;
        }
        return 0;
    }

    function renderNotificationCategoryPicker() {
        const items = asArray(state.categoriesStripItems);
        const selected = resolveNotificationCategoryId(state.notificationDeepLink);
        if (!items.length) {
            return '<div class="lexi-field is-wide"><p class="description">تعذر تحميل التصنيفات. يمكنك لصق رابط التصنيف أو رقمه في الحقل التالي.</p></div>';
        }
        const options = [['', '— اختر التصنيف —']].concat(items.map((item) => {
            const indent = item.depth > 0 ? '  '.repeat(item.depth) + '↳ ' : '';
            return [String(item.id), indent + (item.display_name || item.name || ('#' + item.id))];
        }));
        return selectFieldWrapped('category_pick', 'اختر التصنيف', selected ? String(selected) : '', options);
    }

    function renderNotificationsPanel() {
        const settings = state.firebaseSettings || {};
        const campaigns = state.campaigns || [];
        const deviceStats = state.notificationDeviceStats || {};
        const diagnostics = state.firebaseDiagnostics || {};
        
        const selectedTarget = state.notificationTarget || 'broadcast';
        const showUserField = selectedTarget === 'specific_user';
        const showDeviceField = selectedTarget === 'specific_device';

        return [
            renderToolbar('الإشعارات وحملات Push', 'إرسال الإشعارات للأجهزة وإدارة إعدادات Firebase Cloud Messaging وتاريخ الحملات.', '<button type="button" class="button button-link-delete" data-action="clear-tokens"' + pendingAttr('tokens:clear') + '>' + dashicon('trash') + pendingText('tokens:clear', 'جاري المسح...', 'مسح رموز الأجهزة (Clear Tokens)') + '</button>'),
            
            '<div class="lexi-grid" style="grid-template-columns: 1.2fr 0.8fr; align-items: start;">',
                
                '<div style="display:flex; flex-direction:column; gap:16px;">',

                    '<div class="lexi-card">',
                        '<h3 class="lexi-card-title">' + dashicon('admin-tools') + ' أدوات Firebase والأجهزة</h3>',
                        '<div class="lexi-ops-email-status">',
                            '<span class="lexi-badge">الأجهزة: ' + esc(deviceStats.total_devices || 0) + '</span>',
                            diagnostics.ok !== undefined ? '<span class="lexi-badge ' + (diagnostics.ok ? 'is-active' : 'is-danger') + '">' + esc(diagnostics.ok ? 'Firebase جاهز' : 'Firebase يحتاج مراجعة') + '</span>' : '',
                        '</div>',
                        diagnostics.warning ? '<div class="lexi-error-box" style="padding:10px;font-size:12px;text-align:right;">' + esc(diagnostics.warning) + '</div>' : '',
                        '<div class="lexi-row-actions">',
                            '<button type="button" class="button" data-action="test-firebase-config"' + pendingAttr('firebase:test-config') + '>' + pendingText('firebase:test-config', 'جاري الفحص...', 'اختبار إعدادات Firebase') + '</button>',
                            '<button type="button" class="button" data-action="send-test-notification"' + pendingAttr('notification:send-test') + '>' + pendingText('notification:send-test', 'جاري الإرسال...', 'إرسال إشعار اختبار') + '</button>',
                            '<button type="button" class="button" data-action="refresh-device-stats">تحديث عدد الأجهزة</button>',
                        '</div>',
                    '</div>',
                    
                    '<div class="lexi-card">',
                        '<h3 class="lexi-card-title">' + dashicon('megaphone') + ' إرسال إشعار جديد</h3>',
                        '<p class="lexi-card-meta" style="margin-bottom:14px;">إرسال إشعار فوري للتطبيق و/أو رسالة تنبيه داخلية.</p>',
                        '<form id="lexi-send-notification-form" class="lexi-form-grid" onsubmit="return false;">',
                            selectFieldWrapped('target', 'المستهدف (Target)', selectedTarget, [
                                ['broadcast', 'جميع مستخدمي التطبيق (Broadcast)'],
                                ['everyone', 'الجميع (عملاء وإداريين)'],
                                ['all_admins', 'جميع الإداريين فقط'],
                                ['specific_user', 'مستخدم محدد (User ID)'],
                                ['specific_device', 'جهاز محدد (Device ID)']
                            ]),
                            
                            selectFieldWrapped('type', 'نوع الإشعار', state.notificationType || 'manual', [
                                ['manual', 'إرسال يدوي / عام'],
                                ['announcement', 'إعلان رسمي'],
                                ['offer', 'عرض ترويجي'],
                                ['alert', 'تنبيه عاجل']
                            ]),
                            
                            showUserField ? textField('user_id', 'معرف المستخدم (User ID)', state.notificationUserId || '', 'number') : '',
                            showDeviceField ? textField('device_id', 'معرف الجهاز (Device ID)', state.notificationDeviceId || '') : '',
                            
                            textField('title_ar', 'العنوان (باللغة العربية)', state.notificationTitle || ''),
                            textField('body_ar', 'نص الإشعار (باللغة العربية)', state.notificationBody || ''),
                            
                            selectFieldWrapped('open_mode', 'سلوك الفتح (Open Mode)', state.notificationOpenMode || 'home', [
                                ['home', 'فتح الصفحة الرئيسية'],
                                ['notifications', 'فتح صفحة الإشعارات'],
                                ['deals', 'فتح صفحة العروض'],
                                ['product', 'فتح صفحة منتج محدد (Product ID)'],
                                ['category', 'فتح صفحة تصنيف محدد (Category ID)'],
                                ['external', 'فتح رابط خارجي (External)'],
                                ['in_app', 'فتح داخل التطبيق (رابط مخصص)']
                            ]),
                            state.notificationOpenMode === 'category' ? renderNotificationCategoryPicker() : '',
                            textField('deep_link', state.notificationOpenMode === 'category' ? 'أو الصق رابط التصنيف / رقمه' : 'رابط الفتح العميق (Deep Link)', state.notificationDeepLink || ''),
                            
                            mediaField('image_url', 'رابط صورة الإشعار (Image)', state.notificationImageUrl || '', 'اختر صورة'),
                            
                            '<div class="lexi-field is-wide" style="margin-top:8px;">',
                                checkboxInline('send_push', 'إرسال كتنبيه فوري للأجهزة (FCM Push)', state.notificationSendPush !== false),
                            '</div>',
                            
                            '<div class="lexi-field is-wide" style="margin-top:14px; text-align:left;">',
                                '<button type="button" class="button button-primary" data-action="send-notification" ' + ((state.sendingNotification || state.cooldownActive || isPendingAction('notification:send')) ? 'disabled' : '') + (isPendingAction('notification:send') ? ' aria-busy="true"' : '') + '>',
                                    state.cooldownActive ? 'الرجاء الانتظار...' : pendingText('notification:send', 'جاري الإرسال...', (dashicon('paper-share') + ' إرسال الإشعار الآن')),
                                '</button>',
                            '</div>',
                        '</form>',
                    '</div>',
                    
                    '<div class="lexi-card">',
                        '<h3 class="lexi-card-title">' + dashicon('list-view') + ' سجل حملات الإشعارات</h3>',
                        campaigns.length ? '<div class="lexi-table-card" style="margin-top:10px; overflow-x:auto;">' + renderCampaignsTable(campaigns) + '</div>' + renderCampaignsPagination() : '<div class="lexi-empty" style="margin-top:10px;">لا توجد حملات إشعارات مسجلة.</div>',
                    '</div>',
                
                '</div>',
                
                '<div style="display:flex; flex-direction:column; gap:16px;">',
                    
                    '<div class="lexi-card">',
                        '<h3 class="lexi-card-title">' + dashicon('admin-generic') + ' إعدادات Firebase Cloud Messaging</h3>',
                        '<p class="lexi-card-meta" style="margin-bottom:14px;">تكوين مفاتيح الاتصال بخادم إشعارات Firebase.</p>',
                        '<form id="lexi-firebase-settings-form" class="lexi-form-grid" style="grid-template-columns:1fr;" onsubmit="return false;">',
                            
                            '<div class="lexi-field">',
                                checkboxInline('enabled', 'تفعيل موفر الإشعارات (FCM Enabled)', settings.enabled === 1 || settings.enabled === '1' || settings.enabled === true),
                            '</div>',
                            
                            selectFieldWrapped('provider', 'إصدار واجهة FCM API', settings.provider || 'fcm_http_v1', [
                                ['fcm_http_v1', 'FCM HTTP v1 (الحديث والآمن)'],
                                ['legacy_server_key', 'Legacy Server Key (القديم)']
                            ]),
                            
                            textField('fcm_project_id', 'رقم مشروع Firebase (Project ID)', settings.fcm_project_id || ''),
                            
                            '<div class="lexi-field">',
                                '<label>مفتاح خادم FCM القديم (Server Key)</label>',
                                '<input type="password" data-setting-field="server_key" value="' + attr(settings.server_key || '') + '" placeholder="' + (settings.has_server_key ? '******** (مفرّغ للحماية)' : 'أدخل مفتاح الخادم القديم') + '">',
                            '</div>',
                            
                            '<div class="lexi-field">',
                                '<label>مسار ملف خدمة Firebase (Service Account Path)</label>',
                                '<input type="text" data-setting-field="fcm_service_account_path" value="' + attr(settings.fcm_service_account_path || '') + '" placeholder="' + (settings.has_fcm_service_account_path ? '******** (مخفي للحماية)' : '/absolute/path/to/service-account.json') + '">',
                            '</div>',
                            
                            textField('default_image_url', 'رابط الصورة الافتراضي للإشعارات', settings.default_image_url || ''),
                            
                            selectFieldWrapped('default_open_mode', 'طريقة الفتح الافتراضية', settings.default_open_mode || 'in_app', [
                                ['in_app', 'فتح داخل التطبيق'],
                                ['browser', 'فتح في المتصفح'],
                                ['deals', 'فتح صفحة العروض']
                            ]),
                            
                            textField('ttl_seconds', 'مدة صلاحية الرسالة بالثواني (TTL)', settings.ttl_seconds || 3600, 'number'),
                            
                            settings.config_warning ? '<div class="lexi-error-box" style="padding:10px;font-size:12px;text-align:right;"><strong>تنبيه الإعدادات:</strong> ' + esc(settings.config_warning) + '</div>' : '',
                            
                            '<div style="margin-top:14px; text-align:left;">',
                                '<button type="button" class="button button-primary" data-action="save-firebase-settings"' + pendingAttr('firebase-settings:save') + '>',
                                    pendingText('firebase-settings:save', 'جاري الحفظ...', dashicon('saved') + ' حفظ الإعدادات'),
                                '</button>',
                            '</div>',
                            
                        '</form>',
                    '</div>',
                    
                '</div>',
            
            '</div>'
        ].join('');
    }

    function renderCampaignsTable(campaigns) {
        return [
            '<table class="wp-list-table widefat striped">',
            '<thead><tr>',
            '<th>الحملة</th><th>المستهدف</th><th>النوع</th><th>المستلمين</th><th>النجاح (Push)</th><th>الفشل</th><th>تاريخ الإرسال</th><th>الإجراءات</th>',
            '</tr></thead>',
            '<tbody>',
            campaigns.map((camp) => {
                const deleteKey = 'campaign:delete:' + camp.id;
                const dateStr = camp.created_at ? camp.created_at.replace('T', ' ').slice(0, 16) : '';
                let successRate = '';
                if (camp.targeted_count > 0) {
                    successRate = ' <small class="lexi-card-meta">(' + Math.round((camp.push_success / camp.targeted_count) * 100) + '%)</small>';
                }
                return [
                    '<tr>',
                    '<td><strong>' + esc(camp.title_ar) + '</strong><br><small style="color:var(--lexi-wp-muted);">' + esc(camp.body_ar) + '</small></td>',
                    '<td><code style="font-size:11px;">' + esc(camp.target) + ' (' + esc(camp.audience) + ')</code></td>',
                    '<td><code>' + esc(camp.type) + '</code></td>',
                    '<td>' + esc(camp.stored_count) + '</td>',
                    '<td><span style="color:var(--lexi-wp-success);font-weight:bold;">' + esc(camp.push_success) + '</span>' + successRate + '</td>',
                    '<td><span style="color:var(--lexi-wp-danger);">' + esc(camp.push_failed) + '</span></td>',
                    '<td><span style="font-size:11px;white-space:nowrap;">' + esc(dateStr) + '</span></td>',
                    '<td><button type="button" class="button button-small button-link-delete" data-action="delete-campaign" data-id="' + camp.id + '"' + pendingAttr(deleteKey) + '>' + pendingText(deleteKey, 'جاري الحذف...', 'حذف') + '</button></td>',
                    '</tr>'
                ].join('');
            }).join(''),
            '</tbody></table>'
        ].join('');
    }

    function renderCampaignsPagination() {
        const totalPages = Math.max(1, Math.ceil(state.campaignsTotal / state.campaignsPerPage));
        if (totalPages <= 1) return '';
        
        return [
            '<div class="tablenav" style="margin-top:10px; display:flex; justify-content:space-between; align-items:center;">',
            '<span class="displaying-num">إجمالي الحملات: ' + esc(state.campaignsTotal) + '</span>',
            '<div class="pagination-links" style="display:flex; gap:4px;">',
            state.campaignsPage > 1 ? '<button type="button" class="button button-small" data-action="campaigns-page" data-page="' + (state.campaignsPage - 1) + '">السابق</button>' : '',
            '<span class="paging-input">صفحة ' + esc(state.campaignsPage) + ' من ' + esc(totalPages) + '</span>',
            state.campaignsPage < totalPages ? '<button type="button" class="button button-small" data-action="campaigns-page" data-page="' + (state.campaignsPage + 1) + '">التالي</button>' : '',
            '</div>',
            '</div>'
        ].join('');
    }

    function addQuickOffer() {
        state.quickOffers.unshift(normalizeQuickOffer({
            product_id: '',
            product_name: '',
            product_sku: '',
            image_url: '',
            regular_price: '0',
            sale_price: '0',
            discount_type: 'fixed',
            discount_value: '0',
            duration_minutes: 1440,
            starts_at: '',
            ends_at: '',
            is_active: false,
            status: 'draft',
            priority: 0,
            stock_scope: 'all',
            max_quantity_per_user: '',
        }));
        render();
    }

    async function saveQuickOffer(index) {
        const offer = state.quickOffers[index];
        if (!offer) return;
        if (!offer.product_id) {
            toast('رقم المنتج مطلوب.', true);
            return;
        }
        if (Number(offer.sale_price) <= 0) {
            toast('سعر العرض مطلوب ويجب أن يكون أكبر من الصفر.', true);
            return;
        }
        
        const isNew = !offer.id;
        const durationMinutes = numberValue(offer.duration_minutes, 0);
        if (isNew && durationMinutes < 5) {
            toast('مدة العرض يجب ألا تقل عن 5 دقائق.', true);
            return;
        }

        const body = {
            product_id: Number(offer.product_id),
            regular_price: Number(offer.regular_price),
            sale_price: Number(offer.sale_price),
            discount_type: offer.discount_type,
            discount_value: Number(offer.discount_value),
            priority: Number(offer.priority),
            stock_scope: offer.stock_scope,
            max_quantity_per_user: offer.max_quantity_per_user ? Number(offer.max_quantity_per_user) : null,
            source: offer.source || 'admin_app',
        };

        if (isNew) {
            body.duration_minutes = durationMinutes;
        } else {
            body.starts_at = dateTimeLocalToUnixSeconds(offer.starts_at);
            body.ends_at = dateTimeLocalToUnixSeconds(offer.ends_at);
            if (body.starts_at <= 0 || body.ends_at <= body.starts_at) {
                toast('تاريخ انتهاء العرض يجب أن يكون بعد تاريخ البدء.', true);
                return;
            }
        }

        if (window.lexiAdminData && window.lexiAdminData.debug && window.console) {
            window.console.debug('[Lexi Quick Offer Payload]', body);
        }

        const actionKey = 'quick-offer:save:' + (offer.id || index);

        return commitAndVerify({
            actionKey,
            requestFn: () => request(isNew ? 'quick-offers' : 'quick-offers/' + offer.id, {
                method: isNew ? 'POST' : 'PATCH',
                body,
            }),
            reloadFn: async () => {
                await loadQuickOffers({ cacheBust: true });
                return state.quickOffers;
            },
            verifyFn: (reloaded, response) => {
                const responseData = unwrap(response) || {};
                const savedId = numberValue(responseData.offer_id || (responseData.offer && responseData.offer.id) || offer.id, 0);
                const savedOffer = reloaded.find((item) => (
                    savedId > 0 ? Number(item.id) === savedId : Number(item.product_id) === Number(body.product_id)
                ));
                if (!savedOffer) {
                    return false;
                }
                return Number(savedOffer.product_id) === Number(body.product_id) &&
                       Number(savedOffer.sale_price) === Number(body.sale_price);
            },
            successMessage: 'تم حفظ العرض السريع بنجاح.',
            failureMessage: 'تعذر حفظ العرض السريع حالياً.'
        });
    }

    async function deleteQuickOffer(index) {
        const offer = state.quickOffers[index];
        if (!offer) return;
        
        const ok = await confirmAction('هل تريد حذف هذا العرض السريع نهائياً؟');
        if (!ok) return;
        
        if (!offer.id) {
            state.quickOffers.splice(index, 1);
            render();
            toast('تمت إزالة المسودة.');
            return;
        }
        
        const offerId = numberValue(offer.id, 0);
        if (offerId <= 0) {
            toast('رقم العرض السريع غير صالح.', true);
            return;
        }

        const actionKey = 'quick-offer:delete:' + offerId;

        return commitAndVerify({
            actionKey,
            requestFn: () => request('quick-offers/' + offerId, { method: 'DELETE' }),
            reloadFn: async () => {
                const results = await Promise.all([
                    loadQuickOffers({ cacheBust: true }),
                    loadPublicQuickOffers({ cacheBust: true }),
                ]);
                return {
                    adminOffers: results[0],
                    publicOffers: results[1],
                };
            },
            verifyFn: (reloaded) => {
                const remainsInAdmin = reloaded.adminOffers.some((item) => Number(item.id) === offerId);
                const remainsInPublic = reloaded.publicOffers.some((item) => Number(item.id) === offerId);
                if (remainsInPublic) {
                    throw new Error('تم الحذف من الإدارة لكن الكاش العام ما زال يعيد العرض. يرجى مسح الكاش.');
                }
                return !remainsInAdmin;
            },
            successMessage: 'تم حذف العرض السريع بنجاح.',
            failureMessage: 'تعذر حذف العرض السريع حالياً.'
        });
    }

    async function activateQuickOffer(index) {
        const offer = state.quickOffers[index];
        if (!offer || !offer.id) return;
        
        const actionKey = 'quick-offer:activate:' + offer.id;

        return commitAndVerify({
            actionKey,
            requestFn: () => request('quick-offers/' + offer.id + '/activate', { method: 'POST' }),
            reloadFn: async () => {
                await loadQuickOffers({ cacheBust: true });
                return state.quickOffers;
            },
            verifyFn: (reloaded) => {
                const item = reloaded.find((item) => Number(item.id) === Number(offer.id));
                return item && item.status === 'active';
            },
            successMessage: 'تم تفعيل العرض السريع بنجاح.',
            failureMessage: 'تعذر تفعيل العرض السريع حالياً.'
        });
    }

    async function cancelQuickOffer(index) {
        const offer = state.quickOffers[index];
        if (!offer || !offer.id) return;
        
        const actionKey = 'quick-offer:cancel:' + offer.id;

        return commitAndVerify({
            actionKey,
            requestFn: () => request('quick-offers/' + offer.id + '/cancel', { method: 'POST' }),
            reloadFn: async () => {
                await loadQuickOffers({ cacheBust: true });
                return state.quickOffers;
            },
            verifyFn: (reloaded) => {
                const item = reloaded.find((item) => Number(item.id) === Number(offer.id));
                return item && item.status === 'cancelled';
            },
            successMessage: 'تم إلغاء العرض السريع بنجاح.',
            failureMessage: 'تعذر إلغاء العرض السريع حالياً.'
        });
    }

    async function saveFirebaseSettings() {
        if (!state.firebaseSettings) return;
        const body = Object.assign({}, state.firebaseSettings);
        
        return commitAndVerify({
            actionKey: 'firebase-settings:save',
            requestFn: () => request('admin/notifications/firebase-settings', {
                method: 'PATCH',
                body,
            }),
            reloadFn: async () => {
                await loadFirebaseSettings();
                return state.firebaseSettings;
            },
            verifyFn: (reloaded) => {
                if (!reloaded) return false;
                return reloaded.fcm_project_id === body.fcm_project_id &&
                       reloaded.provider === body.provider;
            },
            successMessage: 'تم حفظ إعدادات Firebase بنجاح.',
            failureMessage: 'تعذر حفظ إعدادات Firebase حالياً.'
        });
    }

    async function sendNotification() {
        if (state.sendingNotification || state.cooldownActive) {
            return;
        }

        const target = state.notificationTarget || 'broadcast';
        const title = state.notificationTitle || '';
        const body = state.notificationBody || '';
        if (!title.trim() || !body.trim()) {
            toast('العنوان والمحتوى مطلوبان.', true);
            return;
        }

        if (target === 'specific_user' && (!state.notificationUserId || Number(state.notificationUserId) <= 0)) {
            toast('معرف المستخدم مطلوب ويجب أن يكون رقماً صحيحاً.', true);
            return;
        }
        if (target === 'specific_device' && !String(state.notificationDeviceId || '').trim()) {
            toast('معرف الجهاز مطلوب.', true);
            return;
        }

        let openMode = state.notificationOpenMode || 'home';
        let deepLink = String(state.notificationDeepLink || '').trim();

        if (openMode === 'category') {
            const categoryId = resolveNotificationCategoryId(deepLink);
            if (!categoryId) {
                toast('اختر تصنيفاً من القائمة أو الصق رابطاً صحيحاً للتصنيف.', true);
                return;
            }
            deepLink = String(categoryId);
        } else if (openMode === 'product') {
            if (!deepLink || !/^\d+$/.test(deepLink)) {
                toast('يجب أن يكون الرابط العميق رقم تعريف موجب للمنتج.', true);
                return;
            }
        } else if (openMode === 'external') {
            if (!deepLink || !/^https?:\/\//i.test(deepLink)) {
                toast('يجب أن يبدأ الرابط العميق بـ http:// أو https:// عند اختيار فتح رابط خارجي.', true);
                return;
            }
        } else if (openMode === 'home') {
            deepLink = '/';
        } else if (openMode === 'notifications') {
            deepLink = '/notifications';
        } else if (openMode === 'deals') {
            deepLink = '/deals';
        } else if (openMode === 'in_app' && !deepLink) {
            openMode = 'home';
            deepLink = '/';
        }

        if (target === 'broadcast' || target === 'everyone' || target === 'all_admins') {
            const confirmed = await confirmAction('سيتم إرسال هذا الإشعار لعدد كبير من المستخدمين. هل تريد المتابعة؟');
            if (!confirmed) {
                return;
            }
        }

        return withPendingAction('notification:send', async () => {
            try {
                const postBody = {
                    target: target,
                    title_ar: title.trim(),
                    body_ar: body.trim(),
                    type: state.notificationType || 'manual',
                    open_mode: openMode,
                    deep_link: deepLink,
                    image_url: state.notificationImageUrl || '',
                    send_push: state.notificationSendPush !== false,
                };
                if (target === 'specific_user') {
                    postBody.user_id = Number(state.notificationUserId || 0);
                } else if (target === 'specific_device') {
                    postBody.device_id = String(state.notificationDeviceId || '').trim();
                }

                const response = await request('admin/notifications/send', {
                    method: 'POST',
                    body: postBody,
                });
                const responseData = unwrap(response) || {};
                const campaignId = responseData.campaign && responseData.campaign.id ? String(responseData.campaign.id) : '';

                await loadCampaigns(1);
                if (campaignId && !state.campaigns.some((campaign) => String(campaign.id) === campaignId)) {
                    throw new Error('تم تنفيذ طلب الإرسال لكن الحملة لم تظهر بعد إعادة التحميل.');
                }

                state.notificationTitle = '';
                state.notificationBody = '';
                state.notificationUserId = '';
                state.notificationDeviceId = '';
                state.notificationDeepLink = '';
                state.notificationImageUrl = '';
                state.notificationTarget = 'broadcast';
                state.notificationOpenMode = 'home';

                state.cooldownActive = true;
                setTimeout(() => {
                    state.cooldownActive = false;
                    render();
                }, 5000);

                state.lastOperation = {
                    ok: true,
                    message: 'تم إرسال الإشعار بنجاح.',
                    at: currentDateTime(),
                };
                toast('تم إرسال الإشعار بنجاح.');
                render();
            } catch (error) {
                state.lastOperation = {
                    ok: false,
                    message: friendlyError(error, 'تعذر إرسال الإشعار حالياً.'),
                    at: currentDateTime(),
                };
                toast(state.lastOperation.message, true);
                render();
            }
        });
    }

    async function testFirebaseConfig() {
        return withPendingAction('firebase:test-config', async () => {
            try {
                const payload = unwrap(await request('admin/notifications/test-config', { method: 'POST' }));
                state.firebaseDiagnostics = payload;
                toast(payload.message || 'تم فحص إعدادات Firebase.');
                render();
            } catch (error) {
                state.firebaseDiagnostics = { ok: false, warning: friendlyError(error, 'تعذر فحص Firebase.') };
                toast(state.firebaseDiagnostics.warning, true);
                render();
            }
        });
    }

    async function sendTestNotification() {
        return withPendingAction('notification:send-test', async () => {
            try {
                const response = unwrap(await request('admin/notifications/send-test', { method: 'POST', body: {} }));
                const campaignId = response && response.campaign && response.campaign.id ? String(response.campaign.id) : '';
                await loadCampaigns(1);
                if (campaignId && !state.campaigns.some((campaign) => String(campaign.id) === campaignId)) {
                    throw new Error('تم إرسال الطلب لكن حملة الاختبار لم تظهر بعد إعادة التحميل.');
                }
                state.lastOperation = {
                    ok: true,
                    message: 'تم إرسال إشعار اختبار للمدير الحالي.',
                    at: currentDateTime(),
                };
                toast('تم إرسال إشعار اختبار للمدير الحالي.');
                render();
            } catch (error) {
                state.lastOperation = {
                    ok: false,
                    message: friendlyError(error, 'تعذر إرسال إشعار الاختبار.'),
                    at: currentDateTime(),
                };
                toast(state.lastOperation.message, true);
                render();
            }
        });
    }

    async function clearDeviceTokens() {
        const ok = await confirmAction('هل تريد مسح جميع رموز الأجهزة؟ سيتعين على المستخدمين إعادة التسجيل عند فتح التطبيق.');
        if (!ok) return;

        return withPendingAction('tokens:clear', async () => {
            try {
                await request('admin/notifications/clear-tokens', { method: 'DELETE' });
                await loadNotificationDeviceStats();
                if (numberValue(state.notificationDeviceStats && state.notificationDeviceStats.total_devices, 0) !== 0) {
                    throw new Error('تم تنفيذ الطلب لكن عدد الأجهزة لم يصبح صفراً بعد إعادة التحميل.');
                }
                state.lastOperation = {
                    ok: true,
                    message: 'تم مسح جميع رموز الأجهزة بنجاح.',
                    at: currentDateTime(),
                };
                toast('تم مسح جميع رموز الأجهزة بنجاح.');
            } catch (error) {
                state.lastOperation = {
                    ok: false,
                    message: friendlyError(error, 'تعذر مسح الرموز حالياً.'),
                    at: currentDateTime(),
                };
                toast(state.lastOperation.message, true);
            }
        });
    }

    async function loadTickets(page = 1) {
        state.ticketsPage = page;
        let url = 'admin/support/tickets?page=' + page + '&per_page=' + state.ticketsPerPage;
        if (state.ticketsFilterStatus) url += '&status=' + state.ticketsFilterStatus;
        if (state.ticketsFilterPriority) url += '&priority=' + state.ticketsFilterPriority;
        if (state.ticketsFilterCategory) url += '&category=' + state.ticketsFilterCategory;
        if (state.ticketsSearchQuery) url += '&q=' + encodeURIComponent(state.ticketsSearchQuery);

        const payload = await request(url);
        const data = unwrap(payload) || {};
        state.tickets = asArray(data.tickets || payload.tickets);
        state.ticketsTotal = numberValue(data.total || payload.total, 0);
    }

    async function loadTicketDetails(ticketId) {
        try {
            state.selectedTicketId = ticketId;
            render();
            const payload = await request('admin/support/tickets/' + ticketId);
            state.selectedTicketDetails = unwrap(payload);
            render();
            const chatBox = document.querySelector('.lexi-chat-box');
            if (chatBox) {
                chatBox.scrollTop = chatBox.scrollHeight;
            }
        } catch (error) {
            toast(friendlyError(error, 'تعذر تحميل تفاصيل التذكرة حالياً.'), true);
        }
    }

    async function submitTicketReply() {
        const id = state.selectedTicketId;
        const msg = state.ticketReplyText || '';
        
        if (!msg.trim()) {
            toast('الرجاء كتابة رد أولاً.', true);
            return;
        }

        const actionKey = 'support:reply:' + id;

        return commitAndVerify({
            actionKey,
            requestFn: () => {
                if (state.ticketNoteText) {
                    return request('admin/support/tickets/' + id + '/note', {
                        method: 'POST',
                        body: { note: msg.trim() },
                    });
                } else {
                    return request('admin/support/tickets/' + id + '/reply', {
                        method: 'POST',
                        body: { message: msg.trim(), as_note: false },
                    });
                }
            },
            reloadFn: async () => {
                await loadTicketDetails(id);
                return state.selectedTicketDetails;
            },
            verifyFn: (reloaded) => {
                if (!reloaded || !Array.isArray(reloaded.messages)) return false;
                const lastMsg = reloaded.messages[reloaded.messages.length - 1];
                const matches = lastMsg && lastMsg.message === msg.trim();
                if (matches) {
                    state.ticketReplyText = '';
                }
                return matches;
            },
            successMessage: 'تم إضافة الرد بنجاح.',
            failureMessage: 'تعذر إرسال الرد حالياً.',
            rollbackFn: async () => {
                state.ticketReplyText = msg;
            }
        });
    }

    async function assignTicketToAgent() {
        const id = state.selectedTicketId;
        const agentId = numberValue(state.assigningAgentId, 0);
        if (agentId <= 0) {
            toast('الرجاء إدخال رقم موظف صحيح.', true);
            return;
        }

        const actionKey = 'support:assign:' + id;

        return commitAndVerify({
            actionKey,
            requestFn: () => request('admin/support/tickets/' + id + '/assign', {
                method: 'PATCH',
                body: { assigned_user_id: agentId },
            }),
            reloadFn: async () => {
                await loadTicketDetails(id);
                return state.selectedTicketDetails;
            },
            verifyFn: (reloaded) => {
                return reloaded && Number(reloaded.assigned_user_id) === agentId;
            },
            successMessage: 'تم تعيين التذكرة بنجاح.',
            failureMessage: 'تعذر تعيين التذكرة حالياً.'
        });
    }

    async function changeTicketStatus(status) {
        const id = state.selectedTicketId;
        const actionKey = 'support:status:' + id;
        return commitAndVerify({
            actionKey,
            requestFn: () => request('admin/support/tickets/' + id, {
                method: 'PATCH',
                body: { status: status },
            }),
            reloadFn: async () => {
                await loadTicketDetails(id);
                await loadTickets(state.ticketsPage);
                return state.selectedTicketDetails;
            },
            verifyFn: (reloaded) => {
                return reloaded && reloaded.status === status;
            },
            successMessage: 'تم تحديث حالة التذكرة.',
            failureMessage: 'تعذر تحديث حالة التذكرة حالياً.'
        });
    }

    async function loadIntelData() {
        state.intelLoading = true;
        render();
        try {
            const range = state.intelRange || '30d';
            
            const [overview, trending, opp, wishlist, search, stock] = await Promise.all([
                request('admin/intel/overview?range=' + range),
                request('admin/intel/trending-products?range=' + range + '&limit=15'),
                request('admin/intel/opportunities?range=' + range + '&limit=15'),
                request('admin/intel/wishlist-top?range=' + range + '&limit=15'),
                request('admin/intel/search?range=' + range + '&limit=20'),
                request('admin/intel/stock-alerts'),
            ]);

            state.intelOverview = unwrap(overview);
            state.intelTrendingProducts = unwrapItems(trending);
            state.intelOpportunities = unwrapItems(opp);
            state.intelWishlistTop = unwrapItems(wishlist);
            state.intelSearchData = unwrap(search);
            state.intelStockAlerts = unwrap(stock);
        } catch (error) {
            toast(friendlyError(error, 'تعذر تحميل بيانات التحليلات والذكاء التجاري حالياً.'), true);
        } finally {
            state.intelLoading = false;
            render();
        }
    }

    function renderSupportPanel() {
        const tickets = state.tickets || [];
        const ticket = state.selectedTicketDetails;
        
        return [
            renderToolbar('تذاكر الدعم الفني', 'إدارة تذاكر الدعم والرد على استفسارات ومشاكل العملاء.', ''),
            '<div class="lexi-support-layout">',
                '<div class="lexi-support-sidebar">',
                    '<h4>تصفية التذاكر</h4>',
                    '<div class="lexi-field">',
                        '<input type="text" id="lexi-support-search" value="' + attr(state.ticketsSearchQuery) + '" placeholder="ابحث برقم التذكرة أو الاسم...">',
                    '</div>',
                    '<div class="lexi-form-grid" style="grid-template-columns:1fr; gap:6px;">',
                        selectFieldWrapped('support_filter_status', 'الحالة', state.ticketsFilterStatus, [
                            ['', 'كل الحالات'],
                            ['open', 'مفتوح'],
                            ['pending_admin', 'بانتظار الإدارة'],
                            ['pending_customer', 'بانتظار العميل'],
                            ['in_progress', 'قيد المتابعة'],
                            ['resolved', 'تم الحل'],
                            ['closed', 'مغلق']
                        ]),
                    '</div>',
                    '<div style="display:flex; justify-content:space-between; margin-top:6px;">',
                        '<button type="button" class="button" data-action="filter-tickets">' + dashicon('filter') + 'تطبيق الفلترة</button>',
                        '<button type="button" class="button" data-action="clear-support-filters">تفريغ</button>',
                    '</div>',
                    '<hr style="margin-block:10px; border:0; border-top:1px solid var(--lexi-border);">',
                    '<h4>قائمة التذاكر (' + state.ticketsTotal + ')</h4>',
                    '<div style="display:flex; flex-direction:column; gap:8px;">',
                        tickets.length ? tickets.map((t) => {
                            const isSelected = Number(state.selectedTicketId) === Number(t.id) ? ' is-selected' : '';
                            const unreadBadge = t.unread_count > 0 ? ' <span class="lexi-badge is-danger" style="margin-inline-start:4px;">' + t.unread_count + '</span>' : '';
                            
                            let statusClass = 'is-muted';
                            if (t.status === 'open' || t.status === 'pending_admin') statusClass = 'is-active';
                            if (t.status === 'resolved') statusClass = 'is-active';
                            if (t.status === 'closed') statusClass = 'is-muted';
                            
                            const statusBadge = '<span class="lexi-badge ' + statusClass + '" style="font-size:10px; padding:2px 4px;">' + esc(t.status_label_ar || t.status) + '</span>';
                            
                            return [
                                '<div class="lexi-ticket-item' + isSelected + '" data-action="select-ticket" data-id="' + t.id + '">',
                                    '<div style="display:flex; justify-content:space-between; align-items:center;">',
                                        '<strong>#' + esc(t.ticket_number) + '</strong>',
                                        '<div>' + statusBadge + unreadBadge + '</div>',
                                    '</div>',
                                    '<div style="font-size:11px; margin-top:4px; font-weight:600;">' + esc(t.name) + ' (' + esc(t.category_label_ar || t.category) + ')</div>',
                                    '<div style="font-size:11px; color:var(--lexi-muted); white-space:nowrap; overflow:hidden; text-overflow:ellipsis;">' + esc(t.subject) + '</div>',
                                '</div>'
                            ].join('');
                        }).join('') : '<div class="lexi-empty">لا توجد تذاكر مطابقة.</div>',
                    '</div>',
                    renderSupportPagination(),
                '</div>',
                
                '<div class="lexi-support-main">',
                    ticket ? [
                        '<div style="display:flex; justify-content:space-between; align-items:start; border-bottom:1px solid var(--lexi-border); padding-bottom:12px; margin-bottom:12px;">',
                            '<div>',
                                '<h3 style="margin:0;">تذكرة #' + esc(ticket.ticket_number) + ': ' + esc(ticket.subject) + '</h3>',
                                '<span class="lexi-card-meta">العميل: ' + esc(ticket.name) + ' · هاتف: ' + esc(ticket.phone) + ' · بريد: ' + esc(ticket.email || 'غير متوفر') + '</span>',
                                '<span class="lexi-card-meta">الأولوية: <strong>' + esc(ticket.priority_label_ar || ticket.priority) + '</strong> · التصنيف: <strong>' + esc(ticket.category_label_ar || ticket.category) + '</strong></span>',
                            '</div>',
                            '<div style="display:flex; gap:8px; align-items:center;">',
                                selectField('ticket_status_change', ticket.status, [
                                    ['open', 'مفتوح'],
                                    ['pending_admin', 'بانتظار الإدارة'],
                                    ['pending_customer', 'بانتظار العميل'],
                                    ['in_progress', 'قيد المتابعة'],
                                    ['resolved', 'تم الحل'],
                                    ['closed', 'مغلق']
                                ]),
                                '<button type="button" class="button" data-action="close-ticket-action"' + pendingAttr('support:status:' + ticket.id) + '>' + dashicon('no') + pendingText('support:status:' + ticket.id, 'جاري الإغلاق...', 'إغلاق التذكرة') + '</button>',
                            '</div>',
                        '</div>',
                        
                        '<div style="display:grid; grid-template-columns: 1fr 280px; gap:16px; flex:1;">',
                            '<div style="display:flex; flex-direction:column; justify-content:space-between; height:100%;">',
                                '<div class="lexi-chat-box">',
                                    asArray(ticket.messages).map((m) => {
                                        let msgClass = 'is-system';
                                        if (m.sender_type === 'customer') msgClass = 'is-customer';
                                        if (m.sender_type === 'agent') msgClass = 'is-agent';
                                        
                                        const senderName = m.sender_type === 'customer' ? ticket.name : (m.sender_type === 'agent' ? 'فريق الدعم' : 'النظام');
                                        const timeStr = m.created_at ? m.created_at.slice(11, 16) : '';
                                        
                                        return [
                                            '<div class="lexi-chat-msg ' + msgClass + '">',
                                                '<strong style="font-size:10px; display:block; margin-bottom:2px;">' + esc(senderName) + '</strong>',
                                                '<div>' + esc(m.message) + '</div>',
                                                '<span class="lexi-chat-meta">' + timeStr + '</span>',
                                            '</div>'
                                        ].join('');
                                    }).join(''),
                                '</div>',
                                
                                '<div style="background:#f9f9f9; padding:12px; border:1px solid var(--lexi-border); border-radius:var(--lexi-radius);">',
                                    '<textarea style="width:100%; height:70px; resize:none;" id="lexi-ticket-reply-input" placeholder="اكتب ردك هنا للعميل...">' + esc(state.ticketReplyText) + '</textarea>',
                                    '<div style="display:flex; justify-content:space-between; align-items:center; margin-top:8px;">',
                                        '<label class="lexi-check"><input type="checkbox" id="lexi-ticket-note-toggle" ' + (state.ticketNoteText ? 'checked' : '') + '> إضافة كملاحظة داخلية (Private Note)</label>',
                                        '<button type="button" class="button button-primary" data-action="send-ticket-reply" ' + pendingAttr('support:reply:' + ticket.id) + '>',
                                            pendingText('support:reply:' + ticket.id, 'جاري الإرسال...', 'إرسال الرد الآن'),
                                        '</button>',
                                    '</div>',
                                '</div>',
                            '</div>',
                            
                            '<div style="border-inline-start:1px solid var(--lexi-border); padding-inline-start:16px;">',
                                '<h4>الموظف المسؤول (Assignee)</h4>',
                                '<div class="lexi-field">',
                                    '<label>رقم الموظف (Admin/Agent User ID)</label>',
                                    '<input type="number" id="lexi-ticket-assign-input" value="' + attr(state.assigningAgentId || ticket.assigned_user_id || '') + '" placeholder="مثال: 1">',
                                '</div>',
                                '<button type="button" class="button" data-action="assign-ticket" style="margin-top:8px; width:100%;"' + pendingAttr('support:assign:' + ticket.id) + '>' + pendingText('support:assign:' + ticket.id, 'جاري التعيين...', dashicon('admin-users') + ' تعيين للموظف') + '</button>',
                                '<hr style="margin-block:14px; border:0; border-top:1px solid var(--lexi-border);">',
                                '<h4>تفاصيل التذكرة الإضافية</h4>',
                                '<p>الحالة: <strong>' + esc(ticket.status_label_ar || ticket.status) + '</strong></p>',
                                '<p>الموظف الحالي: <strong>' + esc(ticket.assigned_agent && ticket.assigned_agent.display_name ? ticket.assigned_agent.display_name : 'غير معين') + '</strong></p>',
                                '<p>تاريخ الإنشاء: <small>' + esc(ticket.created_at) + '</small></p>',
                                '<p>آخر تحديث: <small>' + esc(ticket.updated_at) + '</small></p>',
                            '</div>',
                        '</div>'
                    ].join('') : '<div class="lexi-empty" style="margin:auto;">اختر تذكرة دعم فني من القائمة الجانبية لبدء المحادثة والردود.</div>',
                '</div>',
            '</div>'
        ].join('');
    }

    function renderSupportPagination() {
        const totalPages = Math.max(1, Math.ceil(state.ticketsTotal / state.ticketsPerPage));
        if (totalPages <= 1) return '';
        
        return [
            '<div class="pagination-links" style="display:flex; justify-content:space-between; align-items:center; margin-top:8px;">',
            state.ticketsPage > 1 ? '<button type="button" class="button button-small" data-action="tickets-page" data-page="' + (state.ticketsPage - 1) + '">السابق</button>' : '<span></span>',
            '<span style="font-size:11px;">' + state.ticketsPage + ' / ' + totalPages + '</span>',
            state.ticketsPage < totalPages ? '<button type="button" class="button button-small" data-action="tickets-page" data-page="' + (state.ticketsPage + 1) + '">التالي</button>' : '<span></span>',
            '</div>'
        ].join('');
    }

    function renderIntelPanel() {
        if (state.intelLoading) {
            return '<div class="lexi-loading">جاري تحميل تقارير الذكاء التجاري...</div>';
        }
        
        const overview = state.intelOverview || {};
        const range = state.intelRange || '30d';
        
        return [
            renderToolbar('الذكاء التجاري والتحليلات (Store Intelligence)', 'إحصائيات تفاعلية لمبيعات المتجر، وسلوكيات البحث، والمنتجات الأكثر طلباً وتفضيلاً.', 
                selectField('intel-range-select', range, [
                    ['today', 'اليوم (Today)'],
                    ['7d', 'آخر 7 أيام'],
                    ['30d', 'آخر 30 يوماً']
                ])
            ),
            
            '<div class="lexi-grid" style="grid-template-columns: repeat(4, 1fr);">',
                '<div class="lexi-card lexi-intel-stat-card">',
                    '<div>إجمالي المبيعات</div>',
                    '<div class="lexi-intel-stat-val">$' + esc(overview.revenue !== undefined ? overview.revenue : '0') + '</div>',
                '</div>',
                '<div class="lexi-card lexi-intel-stat-card">',
                    '<div>عدد الطلبات الناجحة</div>',
                    '<div class="lexi-intel-stat-val">' + esc(overview.purchases !== undefined ? overview.purchases : '0') + '</div>',
                '</div>',
                '<div class="lexi-card lexi-intel-stat-card">',
                    '<div>معدل التحويل (Conversion)</div>',
                    '<div class="lexi-intel-stat-val">' + esc(overview.conversion_rate !== undefined ? overview.conversion_rate : '0') + '%</div>',
                '</div>',
                '<div class="lexi-card lexi-intel-stat-card">',
                    '<div>متوسط قيمة السلة (AOV)</div>',
                    '<div class="lexi-intel-stat-val">$' + esc(overview.avg_order_value !== undefined ? overview.avg_order_value : '0') + '</div>',
                '</div>',
            '</div>',
            
            '<div class="lexi-grid" style="grid-template-columns: 1fr 1fr; margin-top:16px;">',
                '<div class="lexi-card">',
                    '<h3 class="lexi-card-title">' + dashicon('chart-line') + ' المنتجات الأكثر رواجاً وتفاعلاً</h3>',
                    '<div class="lexi-table-card" style="margin-top:10px;">',
                        '<table class="wp-list-table widefat striped" style="font-size:12px;">',
                        '<thead><tr><th>المنتج</th><th>المشاهدات</th><th>السلات</th><th>الشراء</th><th>النقاط</th></tr></thead>',
                        '<tbody>',
                        asArray(state.intelTrendingProducts).slice(0, 8).map((p) => [
                            '<tr>',
                            '<td><strong style="font-size:11px;">' + esc(p.name) + '</strong><br><small class="lexi-card-meta">ID: ' + p.product_id + '</small></td>',
                            '<td>' + esc(p.views) + '</td>',
                            '<td>' + esc(p.add_to_cart) + '</td>',
                            '<td>' + esc(p.purchases) + '</td>',
                            '<td><span style="font-weight:bold; color:var(--lexi-primary);">' + esc(p.score) + '</span></td>',
                            '</tr>'
                        ].join('')).join(''),
                        '</tbody></table>',
                    '</div>',
                '</div>',
                
                '<div class="lexi-card">',
                    '<h3 class="lexi-card-title">' + dashicon('search') + ' الكلمات الأكثر بحثاً وسلوك البحث</h3>',
                    '<div class="lexi-table-card" style="margin-top:10px;">',
                        '<table class="wp-list-table widefat striped" style="font-size:12px;">',
                        '<thead><tr><th>كلمة البحث</th><th>عدد مرات البحث</th><th>تنبيه نتائج صفرية</th></tr></thead>',
                        '<tbody>',
                        (state.intelSearchData && asArray(state.intelSearchData.top_queries).slice(0, 8).map((s) => [
                            '<tr>',
                            '<td><strong>' + esc(s.query) + '</strong></td>',
                            '<td>' + esc(s.searches) + '</td>',
                            '<td>' + (s.zero_results > 0 ? '<span style="color:var(--lexi-danger);font-weight:bold;">' + s.zero_results + ' (نتائج صفرية)</span>' : '<span style="color:var(--lexi-success);">متوفر منتجات</span>') + '</td>',
                            '</tr>'
                        ].join('')).join('')) || '<tr><td colspan="3">لا توجد بيانات بحث.</td></tr>',
                        '</tbody></table>',
                    '</div>',
                '</div>',
            '</div>',

            '<div class="lexi-grid" style="grid-template-columns: 1fr 1fr; margin-top:16px;">',
                '<div class="lexi-card">',
                    '<h3 class="lexi-card-title">' + dashicon('warning') + ' تنبيهات المخزون والطلب المرتفع</h3>',
                    '<div class="lexi-table-card" style="margin-top:10px;">',
                        '<table class="wp-list-table widefat striped" style="font-size:12px;">',
                        '<thead><tr><th>المنتج</th><th>المخزون الحالي</th><th>حد الإنذار</th><th>الحالة</th></tr></thead>',
                        '<tbody>',
                        (state.intelStockAlerts && asArray(state.intelStockAlerts.low_stock).slice(0, 8).map((item) => [
                            '<tr>',
                            '<td><strong style="font-size:11px;">' + esc(item.name) + '</strong><br><small class="lexi-card-meta">ID: ' + item.product_id + '</small></td>',
                            '<td><span style="color:var(--lexi-danger);font-weight:bold;">' + esc(item.stock_qty) + '</span></td>',
                            '<td>' + esc(item.low_stock_threshold) + '</td>',
                            '<td><span class="lexi-badge is-danger">مخزون منخفض</span></td>',
                            '</tr>'
                        ].join('')).join('')) || '<tr><td colspan="4">لا توجد تنبيهات مخزون.</td></tr>',
                        '</tbody></table>',
                    '</div>',
                '</div>',
                
                '<div class="lexi-card">',
                    '<h3 class="lexi-card-title">' + dashicon('star-filled') + ' المنتجات الأكثر تفضيلاً (Wishlists)</h3>',
                    '<div class="lexi-table-card" style="margin-top:10px;">',
                        '<table class="wp-list-table widefat striped" style="font-size:12px;">',
                        '<thead><tr><th>المنتج</th><th>السعر</th><th>إجمالي التفضيل</th></tr></thead>',
                        '<tbody>',
                        asArray(state.intelWishlistTop).slice(0, 8).map((w) => [
                            '<tr>',
                            '<td><strong style="font-size:11px;">' + esc(w.name) + '</strong><br><small class="lexi-card-meta">ID: ' + w.product_id + '</small></td>',
                            '<td>$' + esc(w.price) + '</td>',
                            '<td><span style="font-weight:bold; color:var(--lexi-primary);">' + esc(w.favorites_count) + ' مرات</span></td>',
                            '</tr>'
                        ].join('')).join(''),
                        '</tbody></table>',
                    '</div>',
                '</div>',
            '</div>'
        ].join('');
    }

    async function loadOperationsData() {
        state.operationsErrors = {};

        await Promise.all([
            loadOperationsSegment('dashboard', async () => {
                state.dashboardSummary = unwrap(await request('admin/dashboard'));
            }),
            loadOperationsSegment('orders', async () => {
                const query = [
                    'page=' + encodeURIComponent(state.ordersPage),
                    'per_page=' + encodeURIComponent(state.ordersPerPage),
                ];
                if (state.ordersFilterStatus) {
                    query.push('status=' + encodeURIComponent(state.ordersFilterStatus));
                }
                if (state.ordersFilterPayment) {
                    query.push('payment_method=' + encodeURIComponent(state.ordersFilterPayment));
                }

                const data = unwrap(await request('admin/orders?' + query.join('&'))) || {};
                state.orders = asArray(data.items);
                state.ordersTotal = numberValue(data.total, 0);
                state.ordersTotalPages = Math.max(1, numberValue(data.total_pages, 1));
            }),
            loadOperationsSegment('shamcash', async () => {
                const data = unwrap(await request('admin/shamcash/pending?page=1&per_page=8')) || {};
                state.pendingShamcashOrders = asArray(data.orders || data.items);
                state.pendingShamcashTotal = numberValue(data.total, state.pendingShamcashOrders.length);
            }),
            loadOperationsSegment('couriers', async () => {
                const data = unwrap(await request('admin/couriers')) || {};
                state.couriers = asArray(data.items);
            }),
            loadOperationsSegment('courier_report', async () => {
                state.courierReport = unwrap(await request('admin/couriers/report?include_details=0&details_limit=10'));
            }),
            loadOperationsSegment('delivery_audit', async () => {
                const data = unwrap(await request('admin/delivery-audit?page=1&per_page=10')) || {};
                state.deliveryAudit = asArray(data.items);
            }),
            loadOperationsSegment('shipping_cities', async () => {
                state.shippingCities = unwrapItems(await request('admin/shipping/cities'));
            }),
            loadOperationsSegment('shipping_settings', async () => {
                state.shippingSettings = unwrap(await request('admin/shipping/settings'));
            }),
            loadOperationsSegment('notification_settings', async () => {
                state.notificationSettings = unwrap(await request('admin/notification-settings'));
            }),
            loadOperationsSegment('email_diagnostics', async () => {
                state.emailDiagnostics = unwrap(await request('admin/email-diagnostics'));
            }),
        ]);
    }

    async function loadOperationsSegment(key, loader) {
        try {
            await loader();
        } catch (error) {
            state.operationsErrors[key] = error && error.message ? error.message : 'تعذر تحميل هذا الجزء.';
        }
    }

    async function loadShippingData() {
        const [citiesPayload, settingsPayload] = await Promise.all([
            request('admin/shipping/cities?_ts=' + Date.now()),
            request('admin/shipping/settings?_ts=' + Date.now()),
        ]);
        state.shippingCities = unwrapItems(citiesPayload);
        state.shippingSettings = unwrap(settingsPayload);
    }

    function renderOperationsPanel() {
        return [
            renderToolbar('مركز العمليات', 'نظرة تنفيذية على الطلبات، الدفع، التوصيل، الشحن، البريد، وسلامة خدمات التطبيق.', '<button type="button" class="button button-primary" data-action="refresh-operations">' + dashicon('update') + 'تحديث مركز العمليات</button>'),
            renderOperationsHealthStrip(),
            renderOperationsSummary(),
            '<div class="lexi-ops-layout">',
            '<div class="lexi-ops-main">',
            renderOrdersSection(),
            renderShamcashSection(),
            renderDeliveryAuditSection(),
            '</div>',
            '<aside class="lexi-ops-side">',
            renderCouriersSection(),
            renderShippingSettingsSection(),
            renderShippingCitiesSection(),
            renderEmailDiagnosticsSection(),
            renderNotificationRecipientsSection(),
            '</aside>',
            '</div>',
        ].join('');
    }

    function renderOperationsHealthStrip() {
        const errors = Object.keys(state.operationsErrors || {});
        if (!errors.length) {
            return '<div class="lexi-ops-health is-ok">' + dashicon('yes-alt') + '<strong>كل مصادر مركز العمليات استجابت بنجاح.</strong></div>';
        }

        return [
            '<div class="lexi-ops-health is-warning">',
            dashicon('warning'),
            '<div><strong>تم تحميل اللوحة مع بعض التنبيهات.</strong>',
            '<p>' + errors.map((key) => esc(operationSegmentLabel(key) + ': ' + state.operationsErrors[key])).join('<br>') + '</p></div>',
            '</div>',
        ].join('');
    }

    function renderOperationsSummary() {
        const summary = state.dashboardSummary || {};
        const reportSummary = state.courierReport && state.courierReport.summary ? state.courierReport.summary : {};
        const activeCities = asArray(state.shippingCities).filter((city) => bool(city.is_active)).length;

        return [
            '<div class="lexi-ops-stats">',
            renderStatCard('مبيعات اليوم', formatMoney(summary.today_sales, ''), 'طلبات اليوم: ' + numberValue(summary.today_orders_count, 0), 'money-alt'),
            renderStatCard('كل الطلبات', numberValue(summary.total_orders_count, 0), 'قيد المعالجة: ' + numberValue(summary.processing_count, 0), 'cart'),
            renderStatCard('بانتظار التحقق', numberValue(summary.pending_verification_count, 0), 'ShamCash معلق: ' + numberValue(state.pendingShamcashTotal, 0), 'visibility'),
            renderStatCard('المندوبون', asArray(state.couriers).length, 'طلبات نشطة: ' + numberValue(reportSummary.active_assigned_orders_count, 0), 'groups'),
            renderStatCard('مدن الشحن', activeCities, 'إجمالي المدن: ' + asArray(state.shippingCities).length, 'location'),
            '</div>',
        ].join('');
    }

    function renderStatCard(title, value, meta, icon) {
        return [
            '<article class="lexi-card lexi-ops-stat">',
            '<span class="lexi-ops-stat-icon">' + dashicon(icon) + '</span>',
            '<div><span class="lexi-card-meta">' + esc(title) + '</span>',
            '<strong>' + esc(value) + '</strong>',
            '<small>' + esc(meta || '') + '</small></div>',
            '</article>',
        ].join('');
    }

    function renderOrdersSection() {
        return [
            '<section class="lexi-table-card">',
            '<div class="lexi-ops-section-head">',
            '<div><h3>آخر الطلبات</h3><p>متابعة الطلبات النشطة والربط السريع مع WooCommerce.</p></div>',
            '<div class="lexi-ops-filters">',
            selectField('operations_order_status', state.ordersFilterStatus, [
                ['', 'كل الحالات'],
                ['pending-verification', 'بانتظار التحقق'],
                ['processing', 'قيد المعالجة'],
                ['out-for-delivery', 'خرج للتسليم'],
                ['delivered-unpaid', 'تم التسليم - غير مسدد'],
                ['completed', 'مكتمل'],
                ['cancelled', 'ملغي'],
            ]),
            selectField('operations_order_payment', state.ordersFilterPayment, [
                ['', 'كل طرق الدفع'],
                ['cod', 'الدفع عند الاستلام'],
                ['shamcash', 'ShamCash'],
            ]),
            '<button type="button" class="button" data-action="filter-operations-orders">تطبيق</button>',
            '</div>',
            '</div>',
            renderOrdersTable(),
            renderOrdersPagination(),
            '</section>',
        ].join('');
    }

    function renderOrdersTable() {
        if (!state.orders.length) {
            return '<div class="lexi-empty">لا توجد طلبات مطابقة حالياً.</div>';
        }

        return [
            '<div class="lexi-responsive-table"><table class="wp-list-table widefat striped">',
            '<thead><tr><th>الطلب</th><th>العميل</th><th>الحالة</th><th>الدفع</th><th>الإجمالي</th><th>التوصيل</th><th>التاريخ</th><th></th></tr></thead>',
            '<tbody>',
            state.orders.map(renderOrderRow).join(''),
            '</tbody></table></div>',
        ].join('');
    }

    function renderOrderRow(order) {
        const orderId = order.id || order.order_id || '';
        const number = order.order_number || order.number || orderId;
        const customer = order.customer_name || order.billing_name || (order.customer && order.customer.name) || 'عميل';
        const phone = order.customer_phone || order.billing_phone || (order.customer && order.customer.phone) || '';
        const status = order.status_label_ar || order.status_label || order.status || '';
        const payment = order.payment_method_title || order.payment_method || order.payment || '';
        const assignment = order.delivery_assignment || {};
        const courier = assignment.agent && assignment.agent.display_name ? assignment.agent.display_name : (assignment.agent_id ? 'مندوب #' + assignment.agent_id : 'غير معين');
        const created = normalizeDate(order.date_created || order.created_at || order.date || '');
        const total = formatOrderTotal(order);

        return [
            '<tr>',
            '<td><strong>#' + esc(number) + '</strong><br><small class="lexi-card-meta">ID: ' + esc(orderId) + '</small></td>',
            '<td>' + esc(customer) + (phone ? '<br><small class="lexi-card-meta">' + esc(phone) + '</small>' : '') + '</td>',
            '<td><span class="lexi-badge is-warning">' + esc(status || 'غير معروف') + '</span></td>',
            '<td><code>' + esc(payment || '-') + '</code></td>',
            '<td><strong>' + esc(total) + '</strong></td>',
            '<td>' + esc(courier) + '</td>',
            '<td><small>' + esc(created) + '</small></td>',
            '<td><a class="button button-small" href="' + attr(orderAdminUrl(orderId)) + '">فتح</a></td>',
            '</tr>',
        ].join('');
    }

    function renderOrdersPagination() {
        const totalPages = Math.max(1, state.ordersTotalPages || Math.ceil(state.ordersTotal / state.ordersPerPage));
        return [
            '<div class="tablenav lexi-ops-pagination">',
            '<span class="displaying-num">إجمالي الطلبات: ' + esc(state.ordersTotal) + '</span>',
            '<div class="pagination-links">',
            state.ordersPage > 1 ? '<button type="button" class="button button-small" data-action="operations-orders-page" data-page="' + (state.ordersPage - 1) + '">السابق</button>' : '',
            '<span class="paging-input">صفحة ' + esc(state.ordersPage) + ' من ' + esc(totalPages) + '</span>',
            state.ordersPage < totalPages ? '<button type="button" class="button button-small" data-action="operations-orders-page" data-page="' + (state.ordersPage + 1) + '">التالي</button>' : '',
            '</div>',
            '</div>',
        ].join('');
    }

    function renderShamcashSection() {
        const rows = state.pendingShamcashOrders;
        return [
            '<section class="lexi-table-card">',
            '<div class="lexi-ops-section-head"><div><h3>تحقق ShamCash</h3><p>طلبات الدفع التي تحتاج مراجعة إثبات التحويل.</p></div>',
            '<a class="button" href="admin.php?page=wc-orders&status=wc-pending-verificat">عرض في WooCommerce</a></div>',
            rows.length ? [
                '<div class="lexi-responsive-table"><table class="wp-list-table widefat striped">',
                '<thead><tr><th>الطلب</th><th>العميل</th><th>المبلغ</th><th>الإثبات</th><th>التاريخ</th><th></th></tr></thead><tbody>',
                rows.map((order) => {
                    const proof = order.proof || {};
                    return [
                        '<tr>',
                        '<td><strong>#' + esc(order.order_number || order.id) + '</strong></td>',
                        '<td>' + esc(order.customer_name || 'عميل') + '<br><small class="lexi-card-meta">' + esc(order.customer_phone || '') + '</small></td>',
                        '<td>' + esc(formatMoney(order.total, order.currency)) + '</td>',
                        '<td>' + (proof.has_proof ? '<span class="lexi-badge is-active">مرفق</span>' : '<span class="lexi-badge is-danger">غير مرفق</span>') + '</td>',
                        '<td><small>' + esc(normalizeDate(order.date_created)) + '</small></td>',
                        '<td><a class="button button-small" href="' + attr(orderAdminUrl(order.id)) + '">مراجعة</a></td>',
                        '</tr>',
                    ].join('');
                }).join(''),
                '</tbody></table></div>',
            ].join('') : '<div class="lexi-empty">لا توجد طلبات ShamCash معلقة.</div>',
            '</section>',
        ].join('');
    }

    function renderDeliveryAuditSection() {
        return [
            '<section class="lexi-table-card">',
            '<div class="lexi-ops-section-head"><div><h3>سجل التوصيل</h3><p>آخر أحداث التوصيل والتسليم والتحصيل.</p></div></div>',
            state.deliveryAudit.length ? [
                '<div class="lexi-responsive-table"><table class="wp-list-table widefat striped">',
                '<thead><tr><th>الوقت</th><th>الحدث</th><th>الطلب</th><th>المندوب</th><th>السياق</th></tr></thead><tbody>',
                state.deliveryAudit.map((item) => [
                    '<tr>',
                    '<td><small>' + esc(normalizeDate(item.created_at)) + '</small></td>',
                    '<td><code>' + esc(item.event_type || item.action || '-') + '</code></td>',
                    '<td>' + (item.order_id ? '<a href="' + attr(orderAdminUrl(item.order_id)) + '">#' + esc(item.order_id) + '</a>' : '-') + '</td>',
                    '<td>' + esc(item.courier_id || item.actor_id || '-') + '</td>',
                    '<td><small>' + esc(compactPayload(item.payload || item.metadata || item.context || {})) + '</small></td>',
                    '</tr>',
                ].join('')).join(''),
                '</tbody></table></div>',
            ].join('') : '<div class="lexi-empty">لا توجد أحداث توصيل حديثة.</div>',
            '</section>',
        ].join('');
    }

    function renderCouriersSection() {
        const reportItems = state.courierReport && Array.isArray(state.courierReport.items) ? state.courierReport.items : state.couriers;
        return [
            '<section class="lexi-card">',
            '<div class="lexi-card-header"><div><h3 class="lexi-card-title">المندوبون</h3><span class="lexi-card-meta">الحالة والطلبات النشطة وأداء اليوم</span></div></div>',
            reportItems.length ? '<div class="lexi-compact-list">' + reportItems.slice(0, 8).map((courier) => [
                '<div class="lexi-compact-item">',
                '<div><strong>' + esc(courier.display_name || courier.name || ('مندوب #' + courier.id)) + '</strong>',
                '<span class="lexi-card-meta">' + esc(courier.phone || courier.email || '') + '</span></div>',
                '<div class="lexi-compact-metrics">',
                courier.is_available ? '<span class="lexi-badge is-active">متاح</span>' : '<span class="lexi-badge is-muted">غير متاح</span>',
                '<small>نشطة: ' + esc(courier.active_orders_count || 0) + ' · سلم اليوم: ' + esc(courier.delivered_count || courier.delivered_today_count || 0) + '</small>',
                '</div>',
                '</div>',
            ].join('')).join('') + '</div>' : '<div class="lexi-empty">لا يوجد مندوبون مسجلون.</div>',
            '</section>',
        ].join('');
    }

    function renderShippingCitiesSection() {
        return [
            '<section class="lexi-card">',
            '<div class="lexi-card-header"><div><h3 class="lexi-card-title">مدن الشحن</h3><span class="lexi-card-meta">المدن والأسعار المفعلة للتطبيق</span></div></div>',
            state.shippingCities.length ? '<div class="lexi-compact-list">' + state.shippingCities.slice(0, 10).map((city) => [
                '<div class="lexi-compact-item">',
                '<div><strong>' + esc(city.name || '') + '</strong><span class="lexi-card-meta">ترتيب: ' + esc(city.sort_order || 0) + '</span></div>',
                '<div class="lexi-compact-metrics">',
                bool(city.is_active) ? '<span class="lexi-badge is-active">مفعلة</span>' : '<span class="lexi-badge is-muted">موقوفة</span>',
                '<small>' + esc(formatMoney(city.price, '')) + '</small>',
                '</div>',
                '</div>',
            ].join('')).join('') + '</div>' : '<div class="lexi-empty">لا توجد مدن شحن.</div>',
            '</section>',
        ].join('');
    }

    function renderShippingPanel() {
        return [
            renderToolbar('الشحن والمدن', 'إدارة مدن الشحن وحد الشحن المجاني الذي يقرأه التطبيق وcheckout من WordPress.', '<button type="button" class="button button-primary" data-action="refresh-shipping">' + dashicon('update') + 'تحديث بيانات الشحن</button>'),
            '<div class="lexi-shipping-layout">',
            renderShippingSettingsSection(),
            renderShippingCitiesManagementSection(),
            '</div>',
        ].join('');
    }

    function renderShippingCitiesManagementSection() {
        const rows = asArray(state.shippingCities);
        return [
            '<section class="lexi-card lexi-wide-card">',
            '<div class="lexi-card-header"><div><h3 class="lexi-card-title">إدارة مدن الشحن</h3><span class="lexi-card-meta">أضف وعدّل واحذف المدن وأسعارها مباشرة من لوحة ليكسي.</span></div>',
            '<button type="button" class="button button-primary" data-action="add-shipping-city">' + dashicon('plus') + 'إضافة مدينة</button></div>',
            rows.length ? [
                '<div class="lexi-responsive-table"><table class="wp-list-table widefat striped lexi-shipping-table">',
                '<thead><tr><th>المدينة</th><th>السعر</th><th>الحالة</th><th>الترتيب</th><th>إجراءات</th></tr></thead>',
                '<tbody>',
                rows.map(renderShippingCityRow).join(''),
                '</tbody></table></div>',
            ].join('') : '<div class="lexi-empty">لا توجد مدن شحن بعد. اضغط إضافة مدينة للبدء.</div>',
            '</section>',
        ].join('');
    }

    function renderShippingCityRow(city, index) {
        const id = numberValue(city.id, 0);
        const saveKey = 'shipping-city:save:' + (id || index);
        const deleteKey = 'shipping-city:delete:' + (id || index);
        return [
            '<tr data-kind="shipping_city" data-index="' + index + '" data-id="' + attr(id) + '">',
            '<td><input type="text" data-field="name" value="' + attr(city.name || '') + '" placeholder="مثال: دمشق"></td>',
            '<td><input type="number" min="0" step="1" data-field="price" value="' + attr(numberValue(city.price, 0)) + '"></td>',
            '<td><label class="lexi-inline-check"><input type="checkbox" data-field="is_active" ' + (bool(city.is_active) ? 'checked' : '') + '> مفعلة</label></td>',
            '<td><input type="number" min="0" step="1" data-field="sort_order" value="' + attr(numberValue(city.sort_order, 0)) + '"></td>',
            '<td><button type="button" class="button button-primary button-small" data-action="save-shipping-city"' + pendingAttr(saveKey) + '>' + pendingText(saveKey, 'جاري...', 'حفظ') + '</button> ',
            id > 0 ? '<button type="button" class="button button-link-delete button-small" data-action="delete-shipping-city"' + pendingAttr(deleteKey) + '>' + pendingText(deleteKey, 'جاري...', 'حذف') + '</button>' : '<button type="button" class="button button-small" data-action="remove-unsaved-shipping-city">إلغاء</button>',
            '</td>',
            '</tr>',
        ].join('');
    }

    function shippingRowIndex(target, fallbackIndex) {
        const row = target.closest('[data-kind="shipping_city"]');
        return row ? numberValue(row.dataset.index, fallbackIndex) : fallbackIndex;
    }

    function addShippingCity() {
        state.shippingCities = asArray(state.shippingCities).concat([{
            id: 0,
            name: '',
            price: 0,
            is_active: true,
            sort_order: asArray(state.shippingCities).length + 1,
        }]);
        render();
    }

    function collectShippingCityFromDom(row, fallbackCity) {
        const body = {
            id: numberValue(fallbackCity && fallbackCity.id, 0),
            name: '',
            price: 0,
            is_active: true,
            sort_order: 0,
        };
        if (!row) {
            return body;
        }
        body.name = (row.querySelector('[data-field="name"]')?.value || '').trim();
        body.price = numberValue(row.querySelector('[data-field="price"]')?.value, 0);
        body.is_active = !!row.querySelector('[data-field="is_active"]')?.checked;
        body.sort_order = numberValue(row.querySelector('[data-field="sort_order"]')?.value, 0);
        return body;
    }

    function validateShippingCity(body) {
        if (!String(body.name || '').trim()) {
            throw new Error('اسم المدينة مطلوب.');
        }
        if (numberValue(body.price, -1) < 0) {
            throw new Error('سعر الشحن يجب ألا يقل عن صفر.');
        }
        if (!Number.isInteger(numberValue(body.sort_order, 0))) {
            throw new Error('الترتيب يجب أن يكون رقماً صحيحاً.');
        }
    }

    async function saveShippingCity(index) {
        const city = state.shippingCities[index];
        if (!city) return;
        const row = root.querySelector('[data-kind="shipping_city"][data-index="' + String(index) + '"]');
        const body = collectShippingCityFromDom(row, city);
        try {
            validateShippingCity(body);
        } catch (error) {
            toast(friendlyError(error, 'بيانات مدينة الشحن غير صالحة.'), true);
            return;
        }

        const isExisting = numberValue(city.id, 0) > 0;
        const actionKey = 'shipping-city:save:' + (city.id || index);
        return commitAndVerify({
            actionKey,
            requestFn: () => request(isExisting ? 'admin/shipping/cities/' + city.id : 'admin/shipping/cities', {
                method: isExisting ? 'PATCH' : 'POST',
                body,
            }),
            reloadFn: async () => {
                await loadShippingData();
                return state.shippingCities;
            },
            verifyFn: (cities, response) => {
                const saved = unwrap(response) || {};
                const savedId = numberValue(saved.id || city.id, 0);
                const reloaded = asArray(cities).find((candidate) => Number(candidate.id) === Number(savedId));
                return !!reloaded &&
                    String(reloaded.name || '') === String(body.name || '') &&
                    numberValue(reloaded.price, -1) === numberValue(body.price, 0) &&
                    bool(reloaded.is_active) === bool(body.is_active) &&
                    numberValue(reloaded.sort_order, -1) === numberValue(body.sort_order, 0);
            },
            successMessage: 'تم حفظ مدينة الشحن.',
            failureMessage: 'تعذر حفظ مدينة الشحن.',
        });
    }

    async function deleteShippingCity(index) {
        const city = state.shippingCities[index];
        if (!city || numberValue(city.id, 0) <= 0) return;
        if (!confirmAction('هل تريد حذف مدينة الشحن هذه؟')) return;
        return commitAndVerify({
            actionKey: 'shipping-city:delete:' + city.id,
            requestFn: () => request('admin/shipping/cities/' + city.id, { method: 'DELETE' }),
            reloadFn: async () => {
                await loadShippingData();
                return state.shippingCities;
            },
            verifyFn: (cities) => !asArray(cities).some((candidate) => Number(candidate.id) === Number(city.id)),
            successMessage: 'تم حذف مدينة الشحن.',
            failureMessage: 'تعذر حذف مدينة الشحن.',
        });
    }

    function renderShippingSettingsSection() {
        const settings = state.shippingSettings || {};
        const enabled = bool(settings.free_shipping_enabled);
        const threshold = numberValue(settings.free_shipping_threshold, 2500);
        const basis = settings.free_shipping_basis || 'subtotal_after_discount';

        return [
            '<section class="lexi-card" data-kind="shipping_settings">',
            '<div class="lexi-card-header"><div><h3 class="lexi-card-title">الشحن المجاني</h3><span class="lexi-card-meta">إعدادات الشريط وحساب تكلفة الشحن من WordPress</span></div></div>',
            '<label class="lexi-inline-check"><input type="checkbox" data-field="free_shipping_enabled" ' + (enabled ? 'checked' : '') + '> تفعيل الشحن المجاني</label>',
            '<div class="lexi-field"><label>حد الشحن المجاني</label><input type="number" min="0" step="1" data-field="free_shipping_threshold" value="' + attr(threshold) + '"></div>',
            '<div class="lexi-field"><label>أساس الحساب</label><select data-field="free_shipping_basis">',
            '<option value="subtotal_after_discount" ' + (basis === 'subtotal_after_discount' ? 'selected' : '') + '>بعد الحسم</option>',
            '<option value="subtotal_before_discount" ' + (basis === 'subtotal_before_discount' ? 'selected' : '') + '>قبل الحسم</option>',
            '</select></div>',
            '<div class="lexi-field"><label>عنوان الشريط</label><input type="text" data-field="banner_title_ar" value="' + attr(settings.banner_title_ar || 'الشحن المجاني') + '"></div>',
            '<div class="lexi-field"><label>نص المبلغ المتبقي</label><input type="text" data-field="banner_missing_template_ar" value="' + attr(settings.banner_missing_template_ar || 'أضف {amount} لتحصل على شحن مجاني.') + '"></div>',
            '<div class="lexi-field"><label>نص النجاح</label><input type="text" data-field="banner_success_message_ar" value="' + attr(settings.banner_success_message_ar || 'رائع! طلبك أصبح مؤهلاً للشحن المجاني.') + '"></div>',
            '<div class="lexi-row-actions"><button type="button" class="button button-primary" data-action="save-shipping-settings"' + pendingAttr('shipping-settings:save') + '>' + pendingText('shipping-settings:save', 'جاري الحفظ...', dashicon('saved') + 'حفظ إعدادات الشحن') + '</button></div>',
            '</section>',
        ].join('');
    }

    async function saveShippingSettings() {
        const card = root.querySelector('[data-kind="shipping_settings"]');
        if (!card) return;

        const body = {
            free_shipping_enabled: !!card.querySelector('[data-field="free_shipping_enabled"]')?.checked,
            free_shipping_threshold: numberValue(card.querySelector('[data-field="free_shipping_threshold"]')?.value, 0),
            free_shipping_basis: card.querySelector('[data-field="free_shipping_basis"]')?.value || 'subtotal_after_discount',
            banner_title_ar: card.querySelector('[data-field="banner_title_ar"]')?.value || '',
            banner_missing_template_ar: card.querySelector('[data-field="banner_missing_template_ar"]')?.value || '',
            banner_success_message_ar: card.querySelector('[data-field="banner_success_message_ar"]')?.value || '',
        };

        if (numberValue(body.free_shipping_threshold, -1) < 0) {
            toast('حد الشحن المجاني يجب ألا يقل عن صفر.', true);
            return;
        }

        return commitAndVerify({
            actionKey: 'shipping-settings:save',
            requestFn: () => request('admin/shipping/settings', { method: 'PATCH', body }),
            reloadFn: async () => {
                await loadShippingData();
                return state.shippingSettings;
            },
            verifyFn: (saved, response) => {
                const responseSettings = unwrap(response) || {};
                const source = responseSettings.free_shipping_threshold !== undefined ? responseSettings : saved;
                return source && numberValue(source.free_shipping_threshold, -1) === body.free_shipping_threshold &&
                    bool(source.free_shipping_enabled) === bool(body.free_shipping_enabled) &&
                    String(source.free_shipping_basis || '') === String(body.free_shipping_basis || '');
            },
            successMessage: 'تم حفظ إعدادات الشحن وتحديث الكاش.',
            failureMessage: 'تعذر حفظ إعدادات الشحن.',
        });
    }

    function renderEmailDiagnosticsSection() {
        const diag = state.emailDiagnostics || {};
        const smtp = asArray(diag.smtp_plugins).join('، ');
        return [
            '<section class="lexi-card">',
            '<div class="lexi-card-header"><div><h3 class="lexi-card-title">تشخيص البريد</h3><span class="lexi-card-meta">إرسال رسائل الإدارة والمحاسبة</span></div></div>',
            '<div class="lexi-ops-email-status">',
            '<span class="lexi-badge ' + (diag.php_mail_available ? 'is-active' : 'is-danger') + '">PHP mail: ' + (diag.php_mail_available ? 'متاح' : 'غير متاح') + '</span>',
            '<span class="lexi-badge ' + (diag.smtp_plugin_active ? 'is-active' : 'is-warning') + '">SMTP: ' + (diag.smtp_plugin_active ? 'مفعل' : 'غير معروف') + '</span>',
            '</div>',
            smtp ? '<p class="lexi-card-meta">إضافات SMTP: ' + esc(smtp) + '</p>' : '',
            diag.last_mail_error ? '<div class="lexi-error-box" style="padding:10px;text-align:right;">' + esc(diag.last_mail_error) + '</div>' : '',
            '<div class="lexi-field"><label>ملاحظة اختبار البريد</label><input type="text" id="lexi-email-test-note" value="' + attr(state.emailTestNote) + '" placeholder="مثال: اختبار من لوحة العمليات"></div>',
            '<div class="lexi-row-actions"><button type="button" class="button button-primary" data-action="send-test-email" ' + (state.sendingTestEmail ? 'disabled' : '') + '>' + (state.sendingTestEmail ? 'جاري الإرسال...' : dashicon('email-alt') + 'إرسال بريد اختبار') + '</button></div>',
            '</section>',
        ].join('');
    }

    function renderNotificationRecipientsSection() {
        const settings = state.notificationSettings || {};
        return [
            '<section class="lexi-card">',
            '<div class="lexi-card-header"><div><h3 class="lexi-card-title">مستلمو التنبيهات</h3><span class="lexi-card-meta">إعدادات البريد المرتبطة بالعمليات</span></div></div>',
            renderEmailList('الإدارة', settings.management_emails),
            renderEmailList('المحاسبة', settings.accounting_emails),
            '<div class="lexi-row-actions"><a class="button" href="admin.php?page=lexi-api-settings">إعدادات البريد</a><button type="button" class="button" data-tab="notifications">إشعارات Push</button></div>',
            '</section>',
        ].join('');
    }

    function renderEmailList(label, emails) {
        const list = asArray(emails).filter(Boolean);
        return [
            '<div class="lexi-ops-email-list">',
            '<strong>' + esc(label) + '</strong>',
            list.length ? list.map((email) => '<code>' + esc(email) + '</code>').join('') : '<span class="lexi-card-meta">غير مضبوط</span>',
            '</div>',
        ].join('');
    }

    function operationSegmentLabel(key) {
        const labels = {
            dashboard: 'ملخص المتجر',
            orders: 'الطلبات',
            shamcash: 'ShamCash',
            couriers: 'المندوبون',
            courier_report: 'تقرير التوصيل',
            delivery_audit: 'سجل التوصيل',
            shipping_cities: 'مدن الشحن',
            shipping_settings: 'إعدادات الشحن',
            notification_settings: 'إعدادات البريد',
            email_diagnostics: 'تشخيص البريد',
        };
        return labels[key] || key;
    }

    async function sendTestEmail() {
        try {
            state.sendingTestEmail = true;
            render();
            const payload = await request('admin/email-diagnostics', {
                method: 'POST',
                body: { note: state.emailTestNote },
            });
            const data = unwrap(payload) || {};
            toast(data.message || 'تم إرسال بريد الاختبار بنجاح.');
            await loadOperationsData();
        } catch (error) {
            toast(friendlyError(error, 'تعذر إرسال بريد الاختبار.'), true);
        } finally {
            state.sendingTestEmail = false;
            render();
        }
    }

    function formatOrderTotal(order) {
        const currency = order.currency || order.currency_code || '';
        const total = order.total || order.total_amount || order.grand_total || 0;
        return formatMoney(total, currency);
    }

    function formatMoney(amount, currency) {
        const value = amount === '' || amount == null ? 0 : Number(amount);
        const normalized = Number.isFinite(value) ? value : 0;
        const formatted = normalized.toLocaleString('ar-SY', {
            minimumFractionDigits: Number.isInteger(normalized) ? 0 : 2,
            maximumFractionDigits: 2,
        });
        return currency ? formatted + ' ' + currency : formatted;
    }

    function normalizeDate(value) {
        const raw = String(value || '').trim();
        if (!raw) {
            return '';
        }
        return raw.replace('T', ' ').replace('Z', '').slice(0, 16);
    }

    function orderAdminUrl(orderId) {
        return 'admin.php?page=wc-orders&action=edit&id=' + encodeURIComponent(orderId || '');
    }

    function compactPayload(payload) {
        if (!payload || typeof payload !== 'object') {
            return String(payload || '');
        }
        const entries = Object.keys(payload).slice(0, 4).map((key) => key + ': ' + payload[key]);
        return entries.join(' · ');
    }

    function renderSettingsPanel() {
        const version = state.homeVersion || {};
        const appSettings = normalizeAppSettings(state.appSettings);
        return [
            renderToolbar('الإعدادات والكاش', 'تحكم بإعدادات التطبيق العامة وافحص إصدار محتوى الرئيسية الذي يقرأه Flutter.', '<button type="button" class="button button-primary" data-action="refresh">' + dashicon('update') + 'فحص الإصدار</button>'),
            '<div class="lexi-card">',
            '<h3 class="lexi-card-title">حالة Home Version</h3>',
            '<p>Version: <strong>' + esc(version.version || 'غير متاح') + '</strong></p>',
            '<p>Updated at: <strong>' + esc(version.updated_at || 'غير متاح') + '</strong></p>',
            '<p class="lexi-card-meta">حفظ البانرات أو العلامات أو تبويبات أفضل الاختيارات يستدعي وظائف الإضافة الحالية لتحديث transients وقوائم المنتجات.</p>',
            '</div>',
            renderAppSettingsCard(appSettings),
        ].join('');
    }

    function renderAppSettingsCard(settings) {
        return [
            '<article class="lexi-card lexi-wide-card" data-kind="app_settings" data-index="0">',
            '<div class="lexi-card-header"><div><h3 class="lexi-card-title">إعدادات التطبيق العامة</h3><span class="lexi-card-meta">تظهر في /app/config بدون أسرار.</span></div>' + activeBadge(!settings.maintenance_mode_enabled) + '</div>',
            '<div class="lexi-form-grid">',
            '<div class="lexi-field is-wide">' + checkboxGroup([
                ['maintenance_mode_enabled', 'تفعيل وضع الصيانة', settings.maintenance_mode_enabled],
                ['force_update_enabled', 'فرض التحديث', settings.force_update_enabled],
                ['show_out_of_stock_products', 'إظهار غير المتوفر', settings.show_out_of_stock_products],
                ['enable_guest_checkout', 'السماح بالشراء كضيف', settings.enable_guest_checkout],
                ['enable_wishlist', 'تفعيل المفضلة', settings.enable_wishlist],
                ['enable_reviews', 'تفعيل التقييمات', settings.enable_reviews],
                ['enable_quick_offers', 'تفعيل العروض السريعة', settings.enable_quick_offers],
                ['enable_ai_recommendations', 'تفعيل توصيات AI', settings.enable_ai_recommendations],
                ['enable_categories_auto_scroll', 'تحريك التصنيفات تلقائياً', settings.enable_categories_auto_scroll],
            ]) + '</div>',
            textField('maintenance_message_ar', 'رسالة الصيانة', settings.maintenance_message_ar),
            textField('minimum_android_version', 'أقل إصدار Android', settings.minimum_android_version),
            textField('minimum_ios_version', 'أقل إصدار iOS', settings.minimum_ios_version),
            textField('latest_android_version', 'آخر إصدار Android', settings.latest_android_version),
            textField('latest_ios_version', 'آخر إصدار iOS', settings.latest_ios_version),
            textField('android_store_url', 'رابط متجر Android', settings.android_store_url),
            textField('ios_store_url', 'رابط متجر iOS', settings.ios_store_url),
            textField('support_whatsapp', 'واتساب الدعم', settings.support_whatsapp),
            textField('support_phone', 'هاتف الدعم', settings.support_phone),
            textField('support_email', 'بريد الدعم', settings.support_email),
            textField('business_hours', 'ساعات العمل', settings.business_hours),
            textField('currency_code', 'رمز العملة', settings.currency_code),
            textField('currency_symbol_ar', 'رمز العملة عربي', settings.currency_symbol_ar),
            textField('default_locale', 'اللغة الافتراضية', settings.default_locale),
            numberField('home_auto_refresh_seconds', 'تحديث الرئيسية بالثواني', settings.home_auto_refresh_seconds),
            '</div>',
            '<div class="lexi-row-actions">',
            '<button type="button" class="button button-primary" data-action="save-app-settings"' + pendingAttr('app-settings:save') + '>' + pendingText('app-settings:save', 'جاري الحفظ...', 'حفظ إعدادات التطبيق') + '</button>',
            '<a class="button" href="' + attr((apiRoot() || '') + 'app/config') + '" target="_blank" rel="noopener">معاينة /app/config</a>',
            '</div>',
            '</article>',
        ].join('');
    }

    function renderToolbar(title, description, actionsHtml) {
        const refreshButton = '<button type="button" class="button" data-action="refresh-active-tab">' + dashicon('update') + 'إعادة تحميل من الخادم</button>';
        return [
            '<div class="lexi-toolbar">',
            '<div><h2>' + esc(title) + '</h2><p>' + esc(description) + '</p></div>',
            '<div class="lexi-admin-actions">' + refreshButton + (actionsHtml || '') + '</div>',
            '</div>',
        ].join('');
    }

    function activeBadge(isActive) {
        return isActive ? '<span class="lexi-badge is-active">مفعل</span>' : '<span class="lexi-badge is-muted">مخفي</span>';
    }

    function imagePreview(url, fallbackText) {
        if (url) {
            return '<img src="' + attr(url) + '" alt="" loading="lazy" data-fallback="' + attr(fallbackText || 'تعذر تحميل الصورة') + '">';
        }
        return '<span class="lexi-empty-preview">' + esc(fallbackText || 'لا توجد صورة') + '</span>';
    }

    function textField(field, label, value, type) {
        if ((field === 'background_color' || field === 'accent_color') && (!type || type === 'text')) {
            const cssColor = colorToCss(value, '#ffffff');
            return [
                '<div class="lexi-field lexi-color-field-wrap">',
                '<label>' + esc(label) + '</label>',
                '<div class="lexi-color-input-row">',
                '<span class="lexi-color-preview" style="background:' + attr(cssColor) + ';"></span>',
                '<input type="text" data-field="' + attr(field) + '" value="' + attr(value) + '" placeholder="AARRGGBB أو #RRGGBB">',
                '</div>',
                '</div>',
            ].join('');
        }

        return [
            '<div class="lexi-field">',
            '<label>' + esc(label) + '</label>',
            '<input type="' + attr(type || 'text') + '" data-field="' + attr(field) + '" value="' + attr(value) + '">',
            '</div>',
        ].join('');
    }

    function numberField(field, label, value) {
        return textField(field, label, value, 'number');
    }

    function mediaField(field, label, value, buttonLabel) {
        return [
            '<div class="lexi-field is-wide">',
            '<label>' + esc(label) + '</label>',
            '<div class="lexi-media-row">',
            '<input type="url" data-field="' + attr(field) + '" value="' + attr(value) + '">',
            '<button type="button" class="button" data-action="choose-media" data-media-field="' + attr(field) + '">' + esc(buttonLabel || 'اختيار صورة') + '</button>',
            '</div>',
            '</div>',
        ].join('');
    }

    function selectField(field, value, options) {
        return '<select data-field="' + attr(field) + '">' + options.map((option) => {
            const selected = String(value) === String(option[0]) ? ' selected' : '';
            return '<option value="' + attr(option[0]) + '"' + selected + '>' + esc(option[1]) + '</option>';
        }).join('') + '</select>';
    }

    function selectFieldWrapped(field, label, value, options) {
        return '<div class="lexi-field"><label>' + esc(label) + '</label>' + selectField(field, value, options) + '</div>';
    }

    function checkboxInline(field, label, checked) {
        return '<label class="lexi-check"><input type="checkbox" data-field="' + attr(field) + '"' + (checked ? ' checked' : '') + '> ' + esc(label) + '</label>';
    }

    function checkboxGroup(items) {
        return [
            '<div class="lexi-field is-wide"><div class="lexi-switch-row">',
            items.map((item) => checkboxInline(item[0], item[1], item[2])).join(''),
            '</div></div>',
        ].join('');
    }

    function discoveryIcon(tab) {
        if (tab.icon_url) {
            return '<img src="' + attr(tab.icon_url) + '" alt="" style="width:32px;height:32px;object-fit:contain;">';
        }

        const map = {
            new_arrivals: 'awards',
            best_sellers: 'star-filled',
            trending: 'chart-line',
            online_exclusive: 'smartphone',
            weekly_deals: 'tickets-alt',
            clearance: 'tag',
            refurbished: 'update-alt',
        };
        return dashicon(map[tab.icon_key] || 'star-filled');
    }

    function productImage(product) {
        if (product.image_url) {
            return product.image_url;
        }
        if (product.image) {
            return product.image;
        }
        if (Array.isArray(product.images) && product.images[0]) {
            return product.images[0].src || product.images[0].url || product.images[0];
        }
        return '';
    }

    function productMeta(product) {
        const parts = ['ID: ' + (product.id || '')];
        const sku = product.sku || product.SKU;
        const price = product.price_text || product.price || product.regular_price || product.sale_price;
        const stock = product.stock_status || (product.in_stock === true ? 'متوفر' : product.in_stock === false ? 'غير متوفر' : '');

        if (sku) {
            parts.push('SKU: ' + sku);
        }
        if (price) {
            parts.push('السعر: ' + price);
        }
        if (stock) {
            parts.push('المخزون: ' + stock);
        }
        return parts.filter(Boolean).join(' · ');
    }

    function productThumb(product) {
        const image = productImage(product);
        return '<span class="lexi-product-thumb">' + (image ? '<img src="' + attr(image) + '" alt="" loading="lazy">' : dashicon('products')) + '</span>';
    }

    function closestCard(target) {
        return target.closest('[data-kind][data-index]');
    }

    function readFieldValue(input) {
        if (input.type === 'checkbox') {
            return input.checked;
        }
        if (input.type === 'number') {
            return input.value === '' ? '' : numberValue(input.value, 0);
        }
        return input.value;
    }

    function updatePreview(input) {
        const card = closestCard(input);
        if (!card) return;

        const kind = card.dataset.kind;
        const field = input.dataset.field;
        if (field && (field.indexOf('color') !== -1 || field === 'background_color' || field === 'accent_color')) {
            const row = input.closest('.lexi-color-input-row');
            const swatch = row ? row.querySelector('.lexi-color-preview') : null;
            if (swatch) {
                swatch.style.backgroundColor = colorToCss(input.value, '#ffffff');
            }
        }

        if (kind === 'discovery') {
            const preview = card.querySelector('.lexi-tab-preview');
            if (preview) {
                if (field === 'background_color') {
                    preview.style.backgroundColor = colorToCss(input.value, '#eaf7ff');
                } else if (field === 'accent_color') {
                    const cssColor = colorToCss(input.value, '#2271b1');
                    preview.style.borderColor = cssColor;
                    preview.style.color = cssColor;
                } else if (field === 'title_ar') {
                    const strong = preview.querySelector('strong');
                    if (strong) strong.textContent = input.value;
                } else if (field === 'icon_url') {
                    const img = preview.querySelector('img');
                    if (img) {
                        img.src = input.value;
                        img.style.display = input.value ? '' : 'none';
                    }
                }
            }
        } else if (kind === 'banner') {
            if (field === 'title') {
                const titleEl = card.querySelector('.lexi-card-title');
                if (titleEl) titleEl.textContent = input.value || 'بانر بدون عنوان';
            } else if (field === 'image_url') {
                const img = card.querySelector('.lexi-preview img');
                if (img) {
                    img.src = input.value;
                }
            }
        } else if (kind === 'brand') {
            if (field === 'name') {
                const titleEl = card.querySelector('.lexi-card-title');
                if (titleEl) titleEl.textContent = input.value || 'علامة بدون اسم';
            } else if (field === 'logo_url') {
                const img = card.querySelector('.lexi-preview img');
                if (img) {
                    img.src = input.value;
                }
            }
        } else if (kind === 'category_strip') {
            const preview = card.querySelector('.lexi-category-strip-preview');
            if (preview) {
                const item = state.categoriesStripItems[numberValue(card.dataset.index, -1)] || {};
                preview.style.backgroundColor = colorToCss(item.strip_background_color, '#ffffff');
                preview.style.borderColor = colorToCss(item.strip_accent_color, '#dcdcde');
                preview.style.color = colorToCss(item.strip_text_color, '#1d2327');
                const circle = preview.querySelector('.lexi-category-strip-icon');
                if (circle) {
                    circle.style.backgroundColor = colorToCss(item.strip_circle_background_color, '#f8fafc');
                }
                const strong = preview.querySelector('strong');
                if (strong && field === 'strip_label_ar') {
                    strong.textContent = input.value || item.name || '';
                }
            }
        }
    }

    function updateSearchResultsDOM(tabId, search) {
        let resultsContainer = null;
        const isOffer = String(tabId).startsWith('offer_');

        if (isOffer) {
            const index = tabId.replace('offer_', '');
            const card = root.querySelector('[data-kind="quick_offer"][data-index="' + index + '"]');
            if (card) {
                resultsContainer = card.querySelector('.lexi-search-results');
            }
        } else {
            const card = root.querySelector('[data-kind="discovery"][data-tab-id="' + tabId + '"]');
            if (card) {
                resultsContainer = card.querySelector('.lexi-search-results');
            }
        }

        if (!resultsContainer) return;

        const searchResults = asArray(search.items);
        const showSearchBox = search.loading || searchResults.length > 0 || (search.searched && search.query.length >= 2);

        if (showSearchBox) {
            resultsContainer.classList.add('is-open');
        } else {
            resultsContainer.classList.remove('is-open');
        }

        const html = [];
        if (search.loading) {
            html.push('<div class="lexi-empty">جاري البحث...</div>');
        } else if (search.searched && search.query.length >= 2 && !searchResults.length) {
            html.push('<div class="lexi-empty">لا توجد نتائج مطابقة.</div>');
        } else {
            searchResults.forEach((product) => {
                if (isOffer) {
                    const index = tabId.replace('offer_', '');
                    html.push([
                        '<button type="button" class="lexi-search-item" data-action="select-offer-product" data-index="' + index + '" data-product-json="' + attr(JSON.stringify(product)) + '">',
                        productThumb(product),
                        '<span><strong class="lexi-product-name">' + esc(product.name || product.title || 'منتج') + '</strong><span class="lexi-product-meta">' + esc(productMeta(product)) + '</span></span>',
                        '<span class="dashicons dashicons-yes-alt" aria-hidden="true"></span>',
                        '</button>'
                    ].join(''));
                } else {
                    const addKey = 'discovery-item:add:' + tabId + ':' + product.id;
                    html.push([
                        '<button type="button" class="lexi-search-item" data-action="add-product-to-tab" data-tab-id="' + attr(tabId) + '" data-product-id="' + attr(product.id) + '"' + pendingAttr(addKey) + '>',
                        productThumb(product),
                        '<span><strong class="lexi-product-name">' + esc(product.name || product.title || 'منتج') + '</strong><span class="lexi-product-meta">' + esc(productMeta(product)) + '</span></span>',
                        '<span class="dashicons dashicons-plus-alt2" aria-hidden="true"></span>',
                        '</button>'
                    ].join(''));
                }
            });
        }

        resultsContainer.innerHTML = html.join('');
    }

    function updateModelFromInput(input) {
        const card = closestCard(input);
        if (!card || !input.dataset.field) {
            return;
        }

        const index = numberValue(card.dataset.index, -1);
        const value = readFieldValue(input);
        const kind = card.dataset.kind;

        if (kind === 'banner' && state.banners[index]) {
            state.banners[index][input.dataset.field] = value;
        } else if (kind === 'section' && state.sections[index]) {
            state.sections[index][input.dataset.field] = value;
            if (input.dataset.field === 'type') {
                if (value === 'product_discovery_tabs') {
                    state.sections[index].layout = 'circle_navigation_tabs';
                } else {
                    state.sections[index].layout = 'horizontal_rail';
                }
            }
        } else if (kind === 'brand' && state.brands[index]) {
            state.brands[index][input.dataset.field] = value;
        } else if (kind === 'categories_strip_settings') {
            state.categoriesStripSettings = normalizeCategoriesStripSettings(state.categoriesStripSettings);
            state.categoriesStripSettings[input.dataset.field] = value;
        } else if (kind === 'category_strip' && state.categoriesStripItems[index]) {
            state.categoriesStripItems[index][input.dataset.field] = value;
        } else if (kind === 'app_settings') {
            state.appSettings = normalizeAppSettings(state.appSettings);
            state.appSettings[input.dataset.field] = value;
        } else if (kind === 'discovery' && state.discoveryTabs[index]) {
            state.discoveryTabs[index][input.dataset.field] = value;
        } else if (kind === 'quick_offer' && state.quickOffers[index]) {
            state.quickOffers[index][input.dataset.field] = value;
            if (input.dataset.field === 'regular_price' || input.dataset.field === 'discount_value' || input.dataset.field === 'discount_type') {
                recalculateOfferPrices(state.quickOffers[index]);
            }
        }
    }

    function chooseMedia(button) {
        const card = closestCard(button);
        const field = button.dataset.mediaField;
        if (!card || !field) {
            return;
        }

        if (!window.wp || !window.wp.media) {
            toast('مكتبة الوسائط غير متاحة في هذه الصفحة.', true);
            return;
        }

        const frame = window.wp.media({
            title: 'اختيار صورة',
            button: { text: 'استخدام الصورة' },
            multiple: false,
        });

        frame.on('select', () => {
            const attachment = frame.state().get('selection').first().toJSON();
            const url = attachment.url || '';
            const input = card.querySelector('[data-field="' + field + '"]');
            if (input) {
                input.value = url;
                updateModelFromInput(input);
                render();
            }
        });

        frame.open();
    }

    function addBanner() {
        state.banners.unshift(normalizeBanner({
            title: '',
            subtitle: '',
            image_url: '',
            sort_order: state.banners.length + 1,
            is_active: true,
            show_title: true,
            show_subtitle: true,
        }));
        render();
    }

    function addSection() {
        state.sections.unshift(normalizeSection({
            title_ar: 'قسم جديد',
            type: 'manual_products',
            sort_order: state.sections.length + 1,
            is_active: true,
        }));
        render();
    }

    function addBrand() {
        state.brands.unshift(normalizeBrand({
            name: '',
            sort_order: state.brands.length + 1,
            is_active: true,
        }));
        render();
    }

    function addDiscoveryTab() {
        const index = state.discoveryTabs.length + 1;
        state.discoveryTabs.unshift(normalizeDiscoveryTab({
            key: 'custom_tab_' + index,
            title_ar: 'تبويب جديد',
            source: 'manual_products',
            icon_key: 'best_sellers',
            background_color: 'FFEAF7FF',
            accent_color: 'FF2271B1',
            limit: 12,
            sort_order: index,
            is_active: true,
        }));
        render();
    }

    async function deleteItem(kind, index) {
        const collections = {
            banner: state.banners,
            section: state.sections,
            brand: state.brands,
            discovery: state.discoveryTabs,
        };
        const collection = collections[kind];
        const item = collection && collection[index];
        if (!item) {
            return;
        }

        const ok = await confirmAction('هل تريد حذف هذا العنصر؟');
        if (!ok) {
            return;
        }

        if (!item.id) {
            collection.splice(index, 1);
            render();
            toast('تم الحذف بنجاح.');
            return;
        }

        const itemId = String(item.id);
        const actionKey = kind + ':delete:' + itemId;

        const endpoints = {
            banner: 'admin/merch/ad-banners/' + itemId,
            section: 'admin/merch/home-sections/' + itemId,
            brand: 'admin/merch/brands/' + itemId,
            discovery: 'admin/merch/discovery-tabs/' + itemId,
        };

        const reloads = {
            banner: loadBanners,
            section: loadSections,
            brand: loadBrands,
            discovery: loadDiscoveryTabs,
        };

        return commitAndVerify({
            actionKey,
            requestFn: () => request(endpoints[kind], { method: 'DELETE' }),
            reloadFn: async () => {
                await reloads[kind]();
                const reloadedCollections = {
                    banner: state.banners,
                    section: state.sections,
                    brand: state.brands,
                    discovery: state.discoveryTabs,
                };
                return reloadedCollections[kind];
            },
            verifyFn: (reloaded) => {
                return !asArray(reloaded).some((entry) => String(entry.id) === itemId);
            },
            successMessage: 'تم الحذف بنجاح وتحديث كاش الصفحة الرئيسية.',
            failureMessage: 'تعذر حذف العنصر حالياً.'
        });
    }

    root.addEventListener('click', async (event) => {
        const target = event.target instanceof HTMLElement ? event.target.closest('[data-action], [data-tab]') : null;
        if (!target) {
            return;
        }

        if (target.dataset.tab) {
            setActiveTab(target.dataset.tab);
            return;
        }

        const card = closestCard(target);
        const index = card ? numberValue(card.dataset.index, -1) : -1;
        const action = target.dataset.action;

        if (action === 'refresh') {
            refreshAll();
        } else if (action === 'refresh-active-tab') {
            loadActiveTab();
        } else if (action === 'refresh-operations') {
            loadOperationsData().then(() => {
                state.lastLoadedAt = currentDateTime();
                toast('تم تحديث مركز العمليات.');
                render();
            });
        } else if (action === 'filter-operations-orders') {
            state.ordersPage = 1;
            loadOperationsData().then(render);
        } else if (action === 'operations-orders-page') {
            state.ordersPage = numberValue(target.dataset.page, 1);
            loadOperationsData().then(render);
        } else if (action === 'refresh-shipping') {
            loadShippingData().then(() => {
                state.lastLoadedAt = currentDateTime();
                toast('تم تحديث بيانات الشحن.');
                render();
            });
        } else if (action === 'add-shipping-city') {
            addShippingCity();
        } else if (action === 'save-shipping-city') {
            saveShippingCity(shippingRowIndex(target, index));
        } else if (action === 'delete-shipping-city') {
            deleteShippingCity(shippingRowIndex(target, index));
        } else if (action === 'remove-unsaved-shipping-city') {
            state.shippingCities.splice(shippingRowIndex(target, index), 1);
            render();
        } else if (action === 'send-test-email') {
            sendTestEmail();
        } else if (action === 'save-shipping-settings') {
            saveShippingSettings();
        } else if (action === 'add-banner') {
            addBanner();
        } else if (action === 'save-banners') {
            saveBanners();
        } else if (action === 'duplicate-banner' && state.banners[index]) {
            state.banners.splice(index + 1, 0, Object.assign({}, state.banners[index], { id: '', sort_order: index + 2 }));
            render();
        } else if (action === 'delete-banner') {
            deleteItem('banner', index);
        } else if (action === 'add-section') {
            addSection();
        } else if (action === 'save-section') {
            saveSection(index);
        } else if (action === 'delete-section') {
            deleteItem('section', index);
        } else if (action === 'add-brand') {
            addBrand();
        } else if (action === 'save-brand') {
            saveBrand(index);
        } else if (action === 'delete-brand') {
            deleteItem('brand', index);
        } else if (action === 'save-categories-strip-settings') {
            saveCategoriesStripSettings();
        } else if (action === 'save-category-strip-item') {
            saveCategoryStripItem(index);
        } else if (action === 'show-all-category-strip-items') {
            setAllCategoryStripVisibility(true);
        } else if (action === 'hide-all-category-strip-items') {
            setAllCategoryStripVisibility(false);
        } else if (action === 'save-all-category-strip-items') {
            saveAllCategoryStripItems();
        } else if (action === 'reset-category-strip-colors') {
            resetCategoryStripColors(index);
        } else if (action === 'move-category-strip') {
            reorderCategoriesStrip(index, target.dataset.direction);
        } else if (action === 'preview-category-strip-payload' && state.categoriesStripItems[index]) {
            window.alert(JSON.stringify(categoryStripItemBody(state.categoriesStripItems[index]), null, 2));
        } else if (action === 'add-discovery-tab') {
            addDiscoveryTab();
        } else if (action === 'save-discovery-tab') {
            saveDiscoveryTab(index);
        } else if (action === 'delete-discovery-tab') {
            deleteItem('discovery', index);
        } else if (action === 'load-discovery-items') {
            loadDiscoveryItems(card.dataset.tabId).catch(() => {});
        } else if (action === 'add-product-to-tab') {
            addProductToTab(target.dataset.tabId, target.dataset.productId);
        } else if (action === 'move-product-in-tab') {
            moveProductInTab(target.dataset.tabId, target.dataset.productId, target.dataset.direction);
        } else if (action === 'remove-product-from-tab') {
            removeProductFromTab(target.dataset.tabId, target.dataset.productId);
        } else if (action === 'choose-media') {
            chooseMedia(target);
        } else if (action === 'add-quick-offer') {
            addQuickOffer();
        } else if (action === 'select-offer-product') {
            selectOfferProduct(Number(target.dataset.index), JSON.parse(target.dataset.productJson));
        } else if (action === 'save-quick-offer') {
            saveQuickOffer(index);
        } else if (action === 'delete-quick-offer') {
            deleteQuickOffer(index);
        } else if (action === 'activate-quick-offer') {
            activateQuickOffer(index);
        } else if (action === 'cancel-quick-offer') {
            cancelQuickOffer(index);
        } else if (action === 'send-notification') {
            sendNotification();
        } else if (action === 'save-firebase-settings') {
            saveFirebaseSettings();
        } else if (action === 'save-app-settings') {
            saveAppSettings();
        } else if (action === 'clear-tokens') {
            clearDeviceTokens();
        } else if (action === 'test-firebase-config') {
            testFirebaseConfig();
        } else if (action === 'send-test-notification') {
            sendTestNotification();
        } else if (action === 'refresh-device-stats') {
            loadNotificationDeviceStats().then(render);
        } else if (action === 'delete-campaign') {
            deleteCampaign(target.dataset.id);
        } else if (action === 'campaigns-page') {
            loadCampaigns(numberValue(target.dataset.page, 1)).then(render);
        } else if (action === 'select-ticket') {
            loadTicketDetails(target.dataset.id);
        } else if (action === 'send-ticket-reply') {
            submitTicketReply();
        } else if (action === 'assign-ticket') {
            assignTicketToAgent();
        } else if (action === 'close-ticket-action') {
            changeTicketStatus('closed');
        } else if (action === 'filter-tickets') {
            loadTickets(1).then(render);
        } else if (action === 'clear-support-filters') {
            state.ticketsFilterStatus = '';
            state.ticketsFilterPriority = '';
            state.ticketsFilterCategory = '';
            state.ticketsSearchQuery = '';
            const searchInput = document.getElementById('lexi-support-search');
            if (searchInput) searchInput.value = '';
            loadTickets(1).then(render);
        } else if (action === 'tickets-page') {
            loadTickets(numberValue(target.dataset.page, 1)).then(render);
        }
    });

    root.addEventListener('input', (event) => {
        const input = event.target;
        if (!(input instanceof HTMLInputElement) && !(input instanceof HTMLTextAreaElement)) {
            return;
        }
        if (input.classList.contains('lexi-color-picker')) {
            const field = input.getAttribute('data-color-target') || '';
            const row = input.closest('.lexi-color-input-row');
            const codeInput = row ? row.querySelector('[data-field="' + field + '"]') : null;
            const preview = row ? row.querySelector('.lexi-color-preview') : null;
            const argb = cssToArgb(input.value, '');
            if (codeInput) {
                codeInput.value = argb;
                updateModelFromInput(codeInput);
                updatePreview(codeInput);
            }
            if (preview) {
                preview.style.background = input.value;
            }
            return;
        }
        if (input.classList.contains('lexi-color-code')) {
            const row = input.closest('.lexi-color-input-row');
            const picker = row ? row.querySelector('.lexi-color-picker') : null;
            const preview = row ? row.querySelector('.lexi-color-preview') : null;
            const css = colorToCss(input.value, '');
            if (css) {
                if (picker) picker.value = css;
                if (preview) preview.style.background = css;
            }
        }
        if (input.dataset.action === 'search-products') {
            scheduleProductSearch(input.dataset.tabId, input.value);
            return;
        }
        if (input.dataset.action === 'search-offer-product') {
            scheduleProductSearch('offer_' + input.dataset.index, input.value);
            return;
        }
        if (input.id === 'lexi-categories-strip-search') {
            const caret = input.selectionStart || input.value.length;
            state.categoriesStripSearch = input.value;
            render();
            const nextSearch = document.getElementById('lexi-categories-strip-search');
            if (nextSearch) {
                nextSearch.focus();
                nextSearch.setSelectionRange(caret, caret);
            }
            return;
        }
        if (input.form && input.form.id === 'lexi-send-notification-form') {
            const field = input.dataset.field;
            const val = readFieldValue(input);
            if (field === 'target') {
                state.notificationTarget = val;
                render();
            } else if (field === 'type') {
                state.notificationType = val;
            } else if (field === 'user_id') {
                state.notificationUserId = val;
            } else if (field === 'device_id') {
                state.notificationDeviceId = val;
            } else if (field === 'title_ar') {
                state.notificationTitle = val;
            } else if (field === 'body_ar') {
                state.notificationBody = val;
            } else if (field === 'open_mode') {
                state.notificationOpenMode = val;
            } else if (field === 'deep_link') {
                state.notificationDeepLink = val;
            } else if (field === 'image_url') {
                state.notificationImageUrl = val;
            } else if (field === 'send_push') {
                state.notificationSendPush = val;
            }
            return;
        }
        if (input.form && input.form.id === 'lexi-firebase-settings-form') {
            const field = input.dataset.field || input.dataset.settingField;
            const val = readFieldValue(input);
            if (state.firebaseSettings) {
                state.firebaseSettings[field] = val;
            }
            return;
        }
        if (input.id === 'lexi-ticket-reply-input') {
            state.ticketReplyText = input.value;
            return;
        }
        if (input.id === 'lexi-ticket-assign-input') {
            state.assigningAgentId = input.value;
            return;
        }
        if (input.id === 'lexi-support-search') {
            state.ticketsSearchQuery = input.value;
            return;
        }
        if (input.id === 'lexi-email-test-note') {
            state.emailTestNote = input.value;
            return;
        }
        updateModelFromInput(input);
        updatePreview(input);
    });

    root.addEventListener('change', (event) => {
        const input = event.target;
        if (!(input instanceof HTMLInputElement) && !(input instanceof HTMLSelectElement) && !(input instanceof HTMLTextAreaElement)) {
            return;
        }
        if (input.form && input.form.id === 'lexi-send-notification-form') {
            const field = input.dataset.field;
            const val = readFieldValue(input);
            if (field === 'target') {
                state.notificationTarget = val;
                render();
            } else if (field === 'type') {
                state.notificationType = val;
            } else if (field === 'open_mode') {
                state.notificationOpenMode = val;
                render();
            } else if (field === 'category_pick') {
                state.notificationDeepLink = val;
                render();
            } else if (field === 'send_push') {
                state.notificationSendPush = val;
            }
            return;
        }
        if (input.form && input.form.id === 'lexi-firebase-settings-form') {
            const field = input.dataset.field || input.dataset.settingField;
            const val = readFieldValue(input);
            if (state.firebaseSettings) {
                state.firebaseSettings[field] = val === true ? 1 : val === false ? 0 : val;
            }
            return;
        }
        if (input.id === 'lexi-ticket-note-toggle') {
            state.ticketNoteText = input.checked;
            return;
        }
        if (input.dataset.field === 'ticket_status_change') {
            changeTicketStatus(input.value);
            return;
        }
        if (input.dataset.field === 'intel-range-select') {
            state.intelRange = input.value;
            loadIntelData();
            return;
        }
        if (input.dataset.field === 'categories_strip_filter') {
            state.categoriesStripFilter = input.value;
            render();
            return;
        }
        if (input.dataset.field === 'support_filter_status') {
            state.ticketsFilterStatus = input.value;
            return;
        }
        if (input.dataset.field === 'operations_order_status') {
            state.ordersFilterStatus = input.value;
            return;
        }
        if (input.dataset.field === 'operations_order_payment') {
            state.ordersFilterPayment = input.value;
            return;
        }
        updateModelFromInput(input);
        updatePreview(input);
        if (input.tagName === 'SELECT' || input.type === 'checkbox' || input.type === 'radio') {
            if (input.closest('[data-kind="banner"], [data-kind="brand"], [data-kind="discovery"], [data-kind="quick_offer"], [data-kind="section"]')) {
                render();
            }
        }
    });

    root.addEventListener('error', (event) => {
        const image = event.target;
        if (!(image instanceof HTMLImageElement) || !image.dataset.fallback || !image.parentElement) {
            return;
        }
        image.parentElement.innerHTML = '<span class="lexi-empty-preview">' + esc(image.dataset.fallback) + '</span>';
    }, true);

    render();
    loadHomeVersion().finally(loadActiveTab);

    window.LexiAdmin = {
        refresh: refreshAll,
    };
}());
