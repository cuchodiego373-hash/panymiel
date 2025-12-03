<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Dashboard Admin - Pan y Miel</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/dashboard.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
</head>
<body>

<nav class="admin-navbar">
    <div class="nav-content">
        <div class="nav-brand">
            <i class="fas fa-bread-slice"></i> Pan y Miel - Admin
        </div>
        <div class="nav-user">
            <span><i class="fas fa-user-shield"></i> ${admin.nombre} ${admin.apellido}</span>
            <a href="${pageContext.request.contextPath}/auth/logout" class="btn-logout">
                <i class="fas fa-sign-out-alt"></i> Salir
            </a>
        </div>
    </div>
</nav>

<div class="container">

    <!-- Bienvenida -->
    <div class="welcome-card">
        <h1>👋 ¡Bienvenido, ${admin.nombre}!</h1>
        <p>Panel de administración - Gestiona tu panadería desde aquí</p>
    </div>

    <!-- Estadísticas Rápidas -->
    <div class="stats-grid">
        <div class="stat-card">
            <div class="stat-icon" style="color: #ffc107;">
                <i class="fas fa-box"></i>
            </div>
            <div class="stat-value">${totalProductos}</div>
            <div class="stat-label">Total Productos</div>
        </div>

        <div class="stat-card">
            <div class="stat-icon" style="color: #17a2b8;">
                <i class="fas fa-shopping-cart"></i>
            </div>
            <div class="stat-value">${totalPedidos}</div>
            <div class="stat-label">Pedidos Totales</div>
        </div>

        <div class="stat-card">
            <div class="stat-icon" style="color: #dc3545;">
                <i class="fas fa-clock"></i>
            </div>
            <div class="stat-value">${pedidosPendientes}</div>
            <div class="stat-label">Pedidos Pendientes</div>
        </div>

        <div class="stat-card">
            <div class="stat-icon" style="color: #28a745;">
                <i class="fas fa-dollar-sign"></i>
            </div>
            <div class="stat-value">${totalVentas}</div>
            <div class="stat-label">Ventas Realizadas</div>
        </div>
    </div>

    <!-- Acciones Rápidas -->
    <h2 style="margin-bottom: 25px; color: #333;">🚀 Acciones Rápidas</h2>
    <div class="actions-grid">

        <div class="action-card">
            <div class="action-icon" style="color: #ffc107;">
                <i class="fas fa-boxes"></i>
            </div>
            <h3>Gestionar Productos</h3>
            <p>Crear, editar o eliminar productos del catálogo</p>
            <a href="${pageContext.request.contextPath}/admin/productos">
                <i class="fas fa-arrow-right"></i> Ir a Productos
            </a>
        </div>

        <div class="action-card">
            <div class="action-icon" style="color: #f5576c;">
                <i class="fas fa-clipboard-list"></i>
            </div>
            <h3>Gestionar Pedidos</h3>
            <p>Ver y actualizar el estado de los pedidos</p>
            <a href="${pageContext.request.contextPath}/admin/pedidos">
                <i class="fas fa-arrow-right"></i> Ir a Pedidos
            </a>
        </div>

        <div class="action-card">
            <div class="action-icon" style="color: #667eea;">
                <i class="fas fa-chart-line"></i>
            </div>
            <h3>Ver Métricas</h3>
            <p>Analiza las ventas y el rendimiento del negocio</p>
            <a href="${pageContext.request.contextPath}/admin/metricas">
                <i class="fas fa-arrow-right"></i> Ver Dashboard
            </a>
        </div>

    </div>

</div>

</body>
</html>