(function () {
    function bindBusyLinks() {
        var links = document.querySelectorAll('.lexi-order-pdf-box a.button, .wc-action-button-lexi_whatsapp_cloud');
        links.forEach(function (link) {
            link.addEventListener('click', function () {
                if (link.dataset.lexiBusy === '1') {
                    return false;
                }
                link.dataset.lexiBusy = '1';
                link.classList.add('disabled');
                var label = link.textContent;
                if (label && label.trim().length > 0) {
                    link.dataset.lexiLabel = label;
                    link.textContent = 'جار المعالجة...';
                }
                window.setTimeout(function () {
                    link.dataset.lexiBusy = '0';
                    link.classList.remove('disabled');
                    if (link.dataset.lexiLabel) {
                        link.textContent = link.dataset.lexiLabel;
                    }
                }, 12000);
            });
        });
    }

    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', bindBusyLinks);
    } else {
        bindBusyLinks();
    }
}());
