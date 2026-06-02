// ============================================================================
// PROJECT: SmartMart Frontend
// FILE: client/src/utils/formatters.js
// DESCRIPTION: Utility formatters for localized currency and date/time
// ============================================================================

/**
 * Formats a numeric value into USD currency layout.
 * @param {number} value
 * @returns {string} - E.g. $1,299.99
 */
export const formatCurrency = (value) => {
    if (value === null || value === undefined) return '$0.00';
    return new Intl.NumberFormat('en-US', {
        style: 'currency',
        currency: 'USD'
    }).format(value);
};

/**
 * Formats a database datetime string into a localized readability stamp.
 * @param {string|Date} value
 * @returns {string} - E.g. Jun 2, 2026, 1:10 AM
 */
export const formatDate = (value) => {
    if (!value) return 'N/A';
    return new Intl.DateTimeFormat('en-US', {
        year: 'numeric',
        month: 'short',
        day: 'numeric',
        hour: '2-digit',
        minute: '2-digit'
    }).format(new Date(value));
};
