<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Métricas y Estadísticas - Admin</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/metricas.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.min.js"></script>

</head>
<body>

<div class="admin-header">
    <div class="container" style="max-width: 1400px; margin: 0 auto; padding: 0 20px;">
        <h1 style="margin: 0;"><i class="fas fa-chart-line"></i> Dashboard de Métricas</h1>
        <p style="margin: 5px 0 0 0; opacity: 0.9;">Análisis de ventas y rendimiento del negocio</p>
    </div>
</div>

<div class="container" style="max-width: 1400px; margin: 0 auto; padding: 20px;">

    <!-- Métricas principales -->
    <div class="metrics-grid">
        <div class="metric-card">
            <div class="metric-icon" style="color: #28a745;">
                <i class="fas fa-dollar-sign"></i>
            </div>
            <div class="metric-value" id="ventasTotales">S/ 0</div>
            <div class="metric-label">Ventas Totales</div>
        </div>

        <div class="metric-card">
            <div class="metric-icon" style="color: #17a2b8;">
                <i class="fas fa-shopping-cart"></i>
            </div>
            <div class="metric-value" id="pedidosTotales">0</div>
            <div class="metric-label">Pedidos Realizados</div>
        </div>

        <div class="metric-card">
            <div class="metric-icon" style="color: #ffc107;">
                <i class="fas fa-boxes"></i>
            </div>
            <div class="metric-value" id="productosMasVendidos">0</div>
            <div class="metric-label">Productos Vendidos</div>
        </div>

        <div class="metric-card">
            <div class="metric-icon" style="color: #dc3545;">
                <i class="fas fa-chart-bar"></i>
            </div>
            <div class="metric-value" id="promedioVenta">S/ 0</div>
            <div class="metric-label">Promedio por Venta</div>
        </div>
    </div>

    <!-- Gráficos -->
    <div style="display: grid; grid-template-columns: 2fr 1fr; gap: 20px; margin-top: 30px;">

        <!-- Gráfico de ventas por día -->
        <div class="chart-container">
            <h3 style="margin-top: 0; color: #333;">📈 Ventas de los Últimos 7 Días</h3>
            <div class="chart-wrapper">
                <canvas id="chartVentas"></canvas>
            </div>
        </div>

        <!-- Top productos -->
        <div class="chart-container">
            <h3 style="margin-top: 0; color: #333;">🏆 Top 5 Productos</h3>
            <ul class="top-list" id="topProductos">
                <!-- Se llena con JS -->
            </ul>
        </div>
    </div>

    <!-- Gráfico de categorías -->
    <div class="chart-container">
        <h3 style="margin-top: 0; color: #333;">🍞 Ventas por Categoría</h3>
        <div class="chart-wrapper" style="height: 300px;">
            <canvas id="chartCategorias"></canvas>
        </div>
    </div>

</div>

<script>
// Datos REALES desde el backend
const datosVentas = {
    ultimos7Dias: {
        labels: [
            <c:forEach var="entry" items="${ventasUltimos7Dias}" varStatus="status">
                '${entry.key}'${!status.last ? ',' : ''}
            </c:forEach>
        ],
        ventas: [
            <c:forEach var="entry" items="${ventasUltimos7Dias}" varStatus="status">
                ${entry.value}${!status.last ? ',' : ''}
            </c:forEach>
        ]
    },
    topProductos: [
        <c:forEach var="producto" items="${topProductos}" varStatus="status">
            {
                nombre: '${producto.nombre}',
                cantidad: ${producto.cantidad},
                total: ${producto.total}
            }${!status.last ? ',' : ''}
        </c:forEach>
    ],
    categorias: {
        labels: [
            <c:forEach var="entry" items="${ventasPorCategoria}" varStatus="status">
                '${entry.key}'${!status.last ? ',' : ''}
            </c:forEach>
        ],
        valores: [
            <c:forEach var="entry" items="${ventasPorCategoria}" varStatus="status">
                ${entry.value}${!status.last ? ',' : ''}
            </c:forEach>
        ]
    }
};

// Calcular métricas desde datos reales
const totalVentas = datosVentas.ultimos7Dias.ventas.reduce((a, b) => a + b, 0);
const totalPedidos = ${pedidosTotales};
const totalProductos = ${productosMasVendidos};
const promedioVenta = ${promedioVenta};

document.getElementById('ventasTotales').textContent = 'S/ ' + ${ventasTotales};
document.getElementById('pedidosTotales').textContent = totalPedidos;
document.getElementById('productosMasVendidos').textContent = totalProductos;
document.getElementById('promedioVenta').textContent = 'S/ ' + promedioVenta.toFixed(2);

// Gráfico de ventas por día
new Chart(document.getElementById('chartVentas'), {
    type: 'line',
    data: {
        labels: datosVentas.ultimos7Dias.labels,
        datasets: [{
            label: 'Ventas (S/)',
            data: datosVentas.ultimos7Dias.ventas,
            borderColor: '#ffc107',
            backgroundColor: 'rgba(255, 193, 7, 0.1)',
            tension: 0.4,
            fill: true,
            pointRadius: 5,
            pointHoverRadius: 7
        }]
    },
    options: {
        responsive: true,
        maintainAspectRatio: false,
        plugins: {
            legend: { display: false }
        },
        scales: {
            y: {
                beginAtZero: true,
                ticks: { callback: v => 'S/ ' + v }
            }
        }
    }
});

// Top productos
const topHTML = datosVentas.topProductos.map((p, i) => `
    <li class="top-item">
        <span><strong>${i + 1}.</strong> ${p.nombre}</span>
        <span style="background: #ffc107; color: white; padding: 3px 10px; border-radius: 12px; font-weight: 600;">
            ${p.cantidad} uds
        </span>
    </li>
`).join('');
document.getElementById('topProductos').innerHTML = topHTML;

// Gráfico de categorías
new Chart(document.getElementById('chartCategorias'), {
    type: 'doughnut',
    data: {
        labels: datosVentas.categorias.labels,
        datasets: [{
            data: datosVentas.categorias.valores,
            backgroundColor: ['#ffc107', '#ff6384', '#36a2eb'],
            borderWidth: 2,
            borderColor: '#fff'
        }]
    },
    options: {
        responsive: true,
        maintainAspectRatio: false,
        plugins: {
            legend: { position: 'bottom' }
        }
    }
});
</script>

</body>
</html>