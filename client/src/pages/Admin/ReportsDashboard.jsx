// ============================================================================
// PROJECT: SmartMart Frontend
// FILE: client/src/pages/Admin/ReportsDashboard.jsx
// DESCRIPTION: Reports Dashboard rendering ADBMS analytical charts using ChartJS
// ============================================================================

import React, { useState, useEffect } from 'react';
import { analyticAPI } from '../../services/api';
import Sidebar from '../../components/Common/Sidebar';
import { formatCurrency } from '../../utils/formatters';
import { 
    Chart as ChartJS, 
    CategoryScale, 
    LinearScale, 
    PointElement, 
    LineElement, 
    BarElement, 
    ArcElement, 
    Title, 
    Tooltip, 
    Legend 
} from 'chart.js';
import { Line, Bar, Doughnut } from 'react-chartjs-2';

// Register Chart.js components
ChartJS.register(
    CategoryScale, 
    LinearScale, 
    PointElement, 
    LineElement, 
    BarElement, 
    ArcElement, 
    Title, 
    Tooltip, 
    Legend
);

const ReportsDashboard = () => {
    const [data, setData] = useState(null);
    const [loading, setLoading] = useState(true);
    const [error, setError] = useState('');

    useEffect(() => {
        fetchMetrics();
    }, []);

    const fetchMetrics = async () => {
        setLoading(true);
        setError('');
        try {
            const res = await analyticAPI.getDashboard();
            setData(res.data.data);
        } catch (err) {
            setError('Failed to query database analytics pipeline.');
            console.error(err);
        } finally {
            setLoading(false);
        }
    };

    if (loading) {
        return (
            <div class="d-flex">
                <Sidebar />
                <div class="flex-grow-1 d-flex justify-content-center align-items-center min-vh-100 bg-dark">
                    <div class="spinner-border text-primary" role="status"></div>
                </div>
            </div>
        );
    }

    if (error || !data) {
        return (
            <div class="d-flex">
                <Sidebar />
                <div class="flex-grow-1 p-5 text-center text-light">
                    <div class="card card-glass border-0 p-5">
                        <span class="fs-1 mb-3">⚠️</span>
                        <h3 class="fw-bold">Analytical Pipeline Offline</h3>
                        <p class="text-secondary">{error || 'Data could not be compiled.'}</p>
                    </div>
                </div>
            </div>
        );
    }

    // Chart 1: Month-over-Month Revenue Growth (Line)
    const lineChartData = {
        labels: data.monthlyGrowth.map(item => `${item.SalesYear}-${item.SalesMonth.toString().padStart(2, '0')}`),
        datasets: [
            {
                label: 'Monthly Net Sales ($)',
                data: data.monthlyGrowth.map(item => item.MonthlySales),
                borderColor: 'rgb(90, 77, 238)',
                backgroundColor: 'rgba(90, 77, 238, 0.1)',
                tension: 0.3,
                fill: true,
                pointBackgroundColor: 'rgb(0, 180, 216)',
                pointBorderColor: '#fff',
            }
        ]
    };

    // Chart 2: Category Sales Contribution (Doughnut)
    const doughnutChartData = {
        labels: data.categoryContribution.map(item => item.CategoryName),
        datasets: [
            {
                label: 'Contribution %',
                data: data.categoryContribution.map(item => item.CategorySales),
                backgroundColor: [
                    'rgba(90, 77, 238, 0.7)',
                    'rgba(0, 180, 216, 0.7)',
                    'rgba(46, 204, 113, 0.7)',
                    'rgba(241, 196, 15, 0.7)',
                    'rgba(231, 76, 60, 0.7)',
                ],
                borderColor: 'rgba(255, 255, 255, 0.05)',
                borderWidth: 1,
            }
        ]
    };

    // Chart 3: Peak Hourly Order Density (Bar)
    // Create ordered array for 24 hours of data
    const hourLabels = Array.from({ length: 24 }, (_, i) => `${i}:00`);
    const hourData = Array.from({ length: 24 }, () => 0);
    data.hourlyDensity.forEach(item => {
        hourData[item.OrderHour] = item.TotalOrdersCount;
    });

    const barChartData = {
        labels: hourLabels,
        datasets: [
            {
                label: 'Order Count',
                data: hourData,
                backgroundColor: 'rgba(0, 180, 216, 0.8)',
                borderRadius: 4,
            }
        ]
    };

    // Chart Options (matching dark aesthetic)
    const darkChartOptions = {
        responsive: true,
        maintainAspectRatio: false,
        plugins: {
            legend: {
                labels: {
                    color: 'rgba(255, 255, 255, 0.7)',
                    font: { family: 'Inter' }
                }
            },
            tooltip: {
                backgroundColor: 'rgba(11, 12, 16, 0.95)',
                titleColor: '#fff',
                bodyColor: '#fff',
                borderColor: 'rgba(255,255,255,0.08)',
                borderWidth: 1
            }
        },
        scales: {
            x: {
                grid: { color: 'rgba(255, 255, 255, 0.02)' },
                ticks: { color: 'rgba(255, 255, 255, 0.5)', font: { family: 'Inter', size: 10 } }
            },
            y: {
                grid: { color: 'rgba(255, 255, 255, 0.02)' },
                ticks: { color: 'rgba(255, 255, 255, 0.5)', font: { family: 'Inter', size: 10 } }
            }
        }
    };

    return (
        <div class="d-flex">
            {/* Admin navigation drawer */}
            <Sidebar />

            <div class="flex-grow-1 p-4 p-md-5 animate-fade-in" style={{ minHeight: 'calc(100vh - 56px)', overflowX: 'hidden' }}>
                <div class="mb-4">
                    <h1 class="fw-bold text-light text-gradient mb-1">Analytical Reports</h1>
                    <p class="text-secondary fs-7 mb-0">Multi-dimensional OLAP summaries computed directly by SQL Server</p>
                </div>

                <div class="row mb-4">
                    {/* Month-over-Month Growth (Line Chart) */}
                    <div class="col-lg-8 mb-4">
                        <div class="card card-glass border-0 p-4 h-100">
                            <h5 class="fw-bold text-light mb-3">Month-over-Month Net Sales Trend</h5>
                            <div style={{ height: '300px' }}>
                                <Line data={lineChartData} options={darkChartOptions} />
                            </div>
                        </div>
                    </div>

                    {/* Sales Share by Category (Doughnut Chart) */}
                    <div class="col-lg-4 mb-4">
                        <div class="card card-glass border-0 p-4 h-100">
                            <h5 class="fw-bold text-light mb-3">Revenue Contribution Share</h5>
                            <div style={{ height: '300px' }} class="d-flex justify-content-center align-items-center">
                                <Doughnut 
                                    data={doughnutChartData} 
                                    options={{
                                        ...darkChartOptions,
                                        scales: {} // Disable scales for Doughnut
                                    }} 
                                />
                            </div>
                        </div>
                    </div>
                </div>

                <div class="row mb-4">
                    {/* Hourly Order Density (Bar Chart) */}
                    <div class="col-lg-12">
                        <div class="card card-glass border-0 p-4">
                            <h5 class="fw-bold text-light mb-3">Peak Hourly Transaction Density</h5>
                            <div style={{ height: '250px' }}>
                                <Bar data={barChartData} options={darkChartOptions} />
                            </div>
                        </div>
                    </div>
                </div>

                {/* Top-Selling Products List Table */}
                <div class="row">
                    <div class="col-lg-12">
                        <div class="card card-glass border-0 p-4">
                            <h5 class="fw-bold text-light mb-3">Product Leaderboard (Top 5 Best Sellers)</h5>
                            <div class="table-responsive">
                                <table class="table table-dark-custom mb-0 fs-7">
                                    <thead>
                                        <tr>
                                            <th>Product Name</th>
                                            <th class="text-center">Units Sold</th>
                                            <th class="text-end">Revenue Accumulated</th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        {data.topProducts.map((p, idx) => (
                                            <tr key={idx}>
                                                <td class="text-light fw-bold">{p.ProductName}</td>
                                                <td class="text-center text-secondary">{p.TotalQuantitySold} units</td>
                                                <td class="text-end text-gradient fw-bold">{formatCurrency(p.TotalRevenue)}</td>
                                            </tr>
                                        ))}
                                    </tbody>
                                </table>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    );
};

export default ReportsDashboard;
// ============================================================================
