document.addEventListener('DOMContentLoaded', () => {
    // Initialize Feather Icons
    feather.replace();

    // Navigation Logic
    const navItems = document.querySelectorAll('.nav-item');
    const screens = document.querySelectorAll('.screen');

    navItems.forEach(item => {
        item.addEventListener('click', () => {
            // Remove active class from all nav items
            navItems.forEach(nav => nav.classList.remove('active'));
            // Add active class to clicked item
            item.classList.add('active');

            // Hide all screens
            screens.forEach(screen => screen.classList.remove('active-screen'));
            
            // Show target screen
            const targetId = item.getAttribute('data-target');
            document.getElementById(targetId).classList.add('active-screen');
            
            // If stats screen is opened for the first time, render chart
            if (targetId === 'statistics' && !window.chartRendered) {
                renderChart();
                window.chartRendered = true;
            }
        });
    });

    // Chart.js render logic
    function renderChart() {
        const ctx = document.getElementById('materialsChart').getContext('2d');
        
        new Chart(ctx, {
            type: 'doughnut',
            data: {
                labels: ['Plastic', 'Metal', 'Paper'],
                datasets: [{
                    data: [15, 8, 18],
                    backgroundColor: [
                        '#4299e1', // Blue
                        '#a0aec0', // Gray
                        '#48bb78'  // Green
                    ],
                    borderWidth: 0,
                    hoverOffset: 4
                }]
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                cutout: '75%',
                plugins: {
                    legend: {
                        position: 'bottom',
                        labels: {
                            padding: 20,
                            usePointStyle: true,
                            font: {
                                family: "'Inter', sans-serif",
                                size: 13
                            }
                        }
                    },
                    tooltip: {
                        backgroundColor: '#2d3748',
                        padding: 12,
                        cornerRadius: 8,
                        titleFont: { family: "'Inter', sans-serif" },
                        bodyFont: { family: "'Inter', sans-serif" },
                    }
                },
                animation: {
                    animateScale: true,
                    animateRotate: true
                }
            }
        });
    }
});
