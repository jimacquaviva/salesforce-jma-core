({
    doInit: function(cmp) {
        const headerColor = cmp.get("v.headerColor");
        const footerColor = cmp.get("v.footerColor");
        const cardMinimumWidth = cmp.get("v.cardMinimumWidth");
        document.documentElement.style.setProperty('--headerColor', headerColor);
        document.documentElement.style.setProperty('--footerColor', footerColor);
        document.documentElement.style.setProperty('--cardMinimumWidth', cardMinimumWidth);
    }
})