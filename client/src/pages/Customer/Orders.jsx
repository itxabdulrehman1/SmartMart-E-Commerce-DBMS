// ============================================================================
// PROJECT: SmartMart Frontend
// FILE: client/src/pages/Customer/Orders.jsx
// DESCRIPTION: Orders history view displaying customer transaction status maps,
//              invoice aggregations, and cancellations.
// ============================================================================

import React, { useState, useEffect } from 'react';
import { orderAPI } from '../../services/api';
import { formatCurrency, formatDate } from '../../utils/formatters';

const Orders = () => {
    const [orders, setOrders] = useState([]);
    const [loading, setLoading] = useState(true);
    const [error, setError] = useState('');
    
    // Invoice Modal States
    const [selectedInvoice, setSelectedInvoice] = useState(null);
    const [invoiceLoading, setInvoiceLoading] = useState(false);
    const [invoiceError, setInvoiceError] = useState('');

    useEffect(() => {
        fetchOrders();
    }, []);

    const fetchOrders = async () => {
        setLoading(true);
        setError('');
        try {
            const res = await orderAPI.getHistory();
            setOrders(res.data.data);
        } catch (err) {
            setError(err.response?.data?.message || 'Failed to retrieve order history.');
            console.error(err);
        } finally {
            setLoading(false);
        }
    };

    const handleCancelOrder = async (orderID) => {
        if (!window.confirm('Are you sure you want to cancel this order? This will restore stock levels.')) {
            return;
        }

        try {
            await orderAPI.cancelOrder(orderID);
            alert('Order cancelled. Stock returned to inventory.');
            fetchOrders();
        } catch (err) {
            alert(err.response?.data?.message || 'Failed to cancel order.');
        }
    };

    const handleDeleteOrder = async (orderID) => {
        if (!window.confirm('Are you sure you want to permanently delete this order from your history? This will also remove payment records.')) {
            return;
        }

        try {
            await orderAPI.deleteOrder(orderID);
            alert('Order successfully deleted from history.');
            fetchOrders();
        } catch (err) {
            alert(err.response?.data?.message || 'Failed to delete order.');
        }
    };

    const handleOpenInvoice = async (orderID) => {
        setInvoiceLoading(true);
        setInvoiceError('');
        setSelectedInvoice(null);
        
        try {
            const res = await orderAPI.getInvoice(orderID);
            setSelectedInvoice(res.data.data);
        } catch (err) {
            setInvoiceError('Failed to load invoice details.');
            console.error(err);
        } finally {
            setInvoiceLoading(false);
        }
    };

    const handleCloseInvoice = () => {
        setSelectedInvoice(null);
        setInvoiceError('');
    };

    return (
        <>
            <div class="container py-5 animate-fade-in">
                <h1 class="fw-bold text-light text-gradient mb-4">Your Order History</h1>

                {error && (
                    <div class="alert alert-danger border-0 rounded-3 text-center mb-4" role="alert">
                        {error}
                    </div>
                )}

                {loading ? (
                    <div class="d-flex justify-content-center align-items-center py-5">
                        <div class="spinner-border text-primary" role="status"></div>
                    </div>
                ) : orders.length === 0 ? (
                    <div class="card card-glass border-0 text-center p-5">
                        <span class="fs-1 mb-3">📦</span>
                        <h3 class="fw-bold text-light">No Orders Found</h3>
                        <p class="text-secondary mb-4">You have not completed any order transactions yet.</p>
                        <a href="/" class="btn btn-premium w-fit mx-auto text-decoration-none">Explore Products</a>
                    </div>
                ) : (
                    <div class="card card-glass border-0 p-4">
                        <div class="table-responsive">
                            <table class="table table-dark-custom mb-0">
                                <thead>
                                    <tr>
                                        <th>Order ID</th>
                                        <th>Date</th>
                                        <th>Status</th>
                                        <th>Subtotal</th>
                                        <th>Tax</th>
                                        <th>Shipping</th>
                                        <th>Total Amount</th>
                                        <th class="text-end">Actions</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    {orders.map(order => (
                                        <tr key={order.OrderID}>
                                            <td class="text-light fw-bold"># {order.OrderID}</td>
                                            <td class="text-secondary">{formatDate(order.OrderDate)}</td>
                                            <td>
                                                <span class={`badge py-1.5 px-2.5 rounded-3 fs-8 ${
                                                    order.OrderStatus === 'Paid' || order.OrderStatus === 'Shipped' ? 'badge-in-stock' :
                                                    order.OrderStatus === 'Cancelled' ? 'bg-danger text-light' : 'badge-low-stock'
                                                }`}>
                                                    {order.OrderStatus}
                                                </span>
                                            </td>
                                            <td class="text-secondary">{formatCurrency(order.SubTotal)}</td>
                                            <td class="text-secondary">{formatCurrency(order.TaxAmount)}</td>
                                            <td class="text-secondary">{formatCurrency(order.ShippingCost)}</td>
                                            <td class="text-gradient fw-bold">{formatCurrency(order.TotalAmount)}</td>
                                            <td class="text-end">
                                                <button 
                                                    onClick={() => handleOpenInvoice(order.OrderID)}
                                                    class="btn btn-premium btn-sm me-2 py-1 px-3 fs-8"
                                                >
                                                    Invoice
                                                </button>
                                                {order.OrderStatus === 'Pending' && (
                                                    <button 
                                                        onClick={() => handleCancelOrder(order.OrderID)}
                                                        class="btn btn-warning btn-sm me-2 py-1 px-3 fs-8 text-dark"
                                                    >
                                                        Cancel
                                                    </button>
                                                )}
                                                <button 
                                                    onClick={() => handleDeleteOrder(order.OrderID)}
                                                    class="btn btn-danger btn-sm py-1 px-3 fs-8"
                                                >
                                                    Delete
                                                </button>
                                            </td>
                                        </tr>
                                    ))}
                                </tbody>
                            </table>
                        </div>
                    </div>
                )}
            </div>

            {/* Modal Backdrop / Dialog for Invoices */}
            {(selectedInvoice || invoiceLoading || invoiceError) && (
                <div class="modal fade show d-block" tabIndex="-1" style={{ background: 'rgba(0,0,0,0.8)' }}>
                    <div class="modal-dialog modal-lg modal-dialog-centered modal-dialog-scrollable">
                        <div class="modal-content card-glass border border-secondary border-opacity-10 shadow-lg text-light">
                            <div class="modal-header border-bottom border-secondary border-opacity-10 py-3">
                                <h5 class="modal-title fw-bold text-gradient">
                                    {invoiceLoading ? 'Loading Invoice...' : `Invoice: Order #${selectedInvoice?.header?.OrderID}`}
                                </h5>
                                <button type="button" class="btn-close btn-close-white" onClick={handleCloseInvoice}></button>
                            </div>
                            
                            <div class="modal-body p-4">
                                {invoiceLoading && (
                                    <div class="d-flex justify-content-center align-items-center py-5">
                                        <div class="spinner-border text-primary" role="status"></div>
                                    </div>
                                )}
                                
                                {invoiceError && (
                                    <div class="alert alert-danger border-0 text-center rounded-3 fs-7" role="alert">
                                        {invoiceError}
                                    </div>
                                )}
                                
                                {selectedInvoice && (
                                    <div>
                                        {/* Invoice Header Details */}
                                        <div class="row mb-4 fs-7 border-bottom border-secondary border-opacity-10 pb-3">
                                            <div class="col-md-6 mb-3 mb-md-0">
                                                <h6 class="text-secondary fw-bold mb-1 uppercase">Customer Details</h6>
                                                <p class="mb-0 text-light fw-bold">{selectedInvoice.header.CustomerName}</p>
                                                <p class="mb-0 text-secondary">{selectedInvoice.header.Email}</p>
                                                <p class="mb-0 text-secondary">{selectedInvoice.header.Phone}</p>
                                            </div>
                                            <div class="col-md-6 text-md-end">
                                                <h6 class="text-secondary fw-bold mb-1 uppercase">Billing / Shipping Details</h6>
                                                <p class="mb-0 text-secondary">Date: <span class="text-light">{formatDate(selectedInvoice.header.OrderDate)}</span></p>
                                                <p class="mb-0 text-secondary">Status: <span class="text-light fw-bold">{selectedInvoice.header.OrderStatus}</span></p>
                                                <p class="mb-0 text-secondary text-truncate">Addr: <span class="text-light">{selectedInvoice.header.ShippingAddress}</span></p>
                                            </div>
                                        </div>

                                        {/* Invoice Items Table */}
                                        <div class="table-responsive mb-4">
                                            <table class="table table-dark-custom mb-0 fs-7">
                                                <thead>
                                                    <tr>
                                                        <th class="py-2">Item</th>
                                                        <th class="py-2 text-center">Qty</th>
                                                        <th class="py-2 text-end">Price</th>
                                                        <th class="py-2 text-end">Discount</th>
                                                        <th class="py-2 text-end">Subtotal</th>
                                                    </tr>
                                                </thead>
                                                <tbody>
                                                    {selectedInvoice.items.map((item, idx) => (
                                                        <tr key={idx}>
                                                            <td class="text-light text-truncate" style={{ maxWidth: '250px' }}>
                                                                <strong>{item.ProductName}</strong>
                                                                <div class="text-secondary fs-8">SKU: {item.SKU}</div>
                                                            </td>
                                                            <td class="text-center text-light">{item.Quantity}</td>
                                                            <td class="text-end text-secondary">{formatCurrency(item.BaseUnitPrice)}</td>
                                                            <td class="text-end text-success">
                                                                {item.DiscountPercent > 0 ? `${item.DiscountPercent}%` : '-'}
                                                            </td>
                                                            <td class="text-end text-light fw-bold">
                                                                {formatCurrency(item.LineTotalNet)}
                                                            </td>
                                                        </tr>
                                                    ))}
                                                </tbody>
                                            </table>
                                        </div>

                                        {/* Invoice Totals Breakdown */}
                                        <div class="row justify-content-end text-end fs-7">
                                            <div class="col-md-5 col-sm-8">
                                                <div class="d-flex justify-content-between mb-1">
                                                    <span class="text-secondary">Subtotal</span>
                                                    <span class="text-light">{formatCurrency(selectedInvoice.header.SubTotal)}</span>
                                                </div>
                                                <div class="d-flex justify-content-between mb-1">
                                                    <span class="text-secondary">Sales Tax</span>
                                                    <span class="text-light">{formatCurrency(selectedInvoice.header.TaxAmount)}</span>
                                                </div>
                                                <div class="d-flex justify-content-between mb-2">
                                                    <span class="text-secondary">Shipping Cost</span>
                                                    <span class="text-light">{formatCurrency(selectedInvoice.header.ShippingCost)}</span>
                                                </div>
                                                <div class="d-flex justify-content-between border-top border-secondary border-opacity-10 pt-2 mb-0">
                                                    <strong class="text-light">Grand Total</strong>
                                                    <strong class="text-gradient fs-5">{formatCurrency(selectedInvoice.header.TotalAmount)}</strong>
                                                </div>
                                            </div>
                                        </div>
                                    </div>
                                )}
                            </div>
                            
                            <div class="modal-footer border-top border-secondary border-opacity-10">
                                <button type="button" class="btn btn-premium-outline py-1.5" onClick={handleCloseInvoice}>Close</button>
                            </div>
                        </div>
                    </div>
                </div>
            )}
        </>
    );
};

export default Orders;
