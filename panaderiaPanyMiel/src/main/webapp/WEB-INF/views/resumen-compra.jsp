<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Resumen de Compra - Pan y Miel</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <script src="https://kit.fontawesome.com/d9cdfd874a.js" crossorigin="anonymous"></script>
</head>
<body>

<header class="header">
    <div class="menu container">
        <a href="${pageContext.request.contextPath}/index" class="logo">Pan y Miel</a>
        <nav class="navbar">
            <ul>
                <li><a href="${pageContext.request.contextPath}/index">Inicio</a></li>
                <li><a href="${pageContext.request.contextPath}/producto">Productos</a></li>
            </ul>
        </nav>
    </div>
</header>

<div class="resumen-container">

    <!-- MENSAJES FLASH -->
    <c:if test="${not empty error}">
        <div style="background:#f8d7da; color:#721c24; padding:15px; border-radius:8px; margin-bottom:20px; border:1px solid #f5c6cb;">
            <strong>⚠️ Error:</strong> ${error}
        </div>
    </c:if>

    <h2 style="text-align: center; color: #fb9c15; margin-bottom: 30px;">
        🛒 Resumen de tu Compra
    </h2>

    <!-- TABLA DE PRODUCTOS -->
    <table class="tabla-resumen">
        <thead>
            <tr>
                <th>Imagen</th>
                <th>Producto</th>
                <th>Precio</th>
                <th>Cantidad</th>
                <th>Subtotal</th>
            </tr>
        </thead>
        <tbody>
            <c:forEach var="item" items="${carrito}">
                <tr>
                    <td>
                        <img src="${item.imagen}" alt="${item.nombre}">
                    </td>
                    <td>
                        <strong>${item.nombre}</strong>
                    </td>
                    <td>
                        S/ <fmt:formatNumber value="${item.precio}" pattern="#,##0.00"/>
                    </td>
                    <td>
                        ${item.cantidad}
                    </td>
                    <td>
                        <strong style="color:#fb9c15;">
                            S/ <fmt:formatNumber value="${item.subtotal}" pattern="#,##0.00"/>
                        </strong>
                    </td>
                </tr>
            </c:forEach>
        </tbody>
    </table>

    <!-- TOTALES -->
    <div class="totales-box">
        <div class="row total">
            <span>Total a Pagar:</span>
            <span>S/ <fmt:formatNumber value="${subtotal}" pattern="#,##0.00"/></span>
        </div>
    </div>

    <!-- FORMULARIO DE COMPRA -->
    <div class="form-compra">
        <h3 style="color:#fb9c15; margin-bottom:20px;">📦 Datos para la entrega</h3>

        <form action="${pageContext.request.contextPath}/pedido/confirmar" method="post" id="formCompra">

            <!-- Método de entrega -->
            <label>Método de entrega: *</label>
            <select name="tipoEntrega" id="tipoEntrega" required onchange="toggleDireccion()">
                <option value="">Seleccione una opción</option>
                <option value="RECOJO_TIENDA">🏪 Recojo en tienda</option>
                <option value="DELIVERY">🚚 Delivery</option>
            </select>

            <!-- Dirección (solo para delivery) -->
            <div id="divDireccion" style="display:none;">
                <label>Dirección de entrega: *</label>
                <input type="text"
                       name="direccionEntrega"
                       id="direccionEntrega"
                       placeholder="Ej: Av. Los Héroes 123, Huancayo">
                <small>* Requerido solo para delivery</small>
            </div>

            <!-- Método de pago -->
            <label>Método de pago: *</label>
            <select name="metodoPago" id="metodoPago" required>
                <option value="">Seleccione una opción</option>
                <option value="EFECTIVO">💵 Efectivo (contra entrega)</option>
                <option value="YAPE">📱 Yape</option>
                <option value="PLIN">📱 Plin</option>
                <option value="TARJETA">💳 Tarjeta</option>
            </select>

            <!-- Tipo de comprobante -->
            <label>Tipo de comprobante:</label>
            <select name="tipoComprobante" id="tipoComprobante" required>
                <option value="BOLETA">Boleta</option>
                <option value="FACTURA">Factura</option>
                <option value="NINGUNO">Sin comprobante</option>
            </select>

            <!-- Observaciones -->
            <label>Observaciones adicionales:</label>
            <textarea name="observaciones"
                      rows="3"
                      placeholder="Ej: Entregar entre 2-4pm, llamar antes de llegar, etc."></textarea>

            <!-- Botones -->
            <div style="display:flex; gap:15px; margin-top:30px;">
                <a href="${pageContext.request.contextPath}/producto"
                   class="btn-1"
                   style="flex:1; text-align:center; background:#6c757d; padding:15px;">
                    ← Seguir Comprando
                </a>
                <button type="submit"
                        class="btn-1"
                        style="flex:2; background:#28a745; font-size:18px; padding:15px;">
                    ✅ Confirmar Pedido
                </button>
            </div>
        </form>
    </div>

</div>

<footer>
    <div class="barra-footer">
        <div class="footer-container">
            <div class="footer-logo">
                <img src="${pageContext.request.contextPath}/img/logo pan.webp" class="logo-footer" alt="Logo">
                <p>Pan y Miel, saborea el buen saber jaujino</p>
            </div>
            <div>
                <h4>Datos de contacto</h4>
                <ul>
                    <li>panymielp@gmail.com</li>
                    <li>924606154</li>
                    <li>Av. sin número 555<br>Junín - Perú</li>
                </ul>
            </div>
        </div>
    </div>
    <div class="footer-copy">© PAN Y MIEL - 2025</div>
</footer>

<script>
// Mostrar/ocultar campo de dirección según tipo de entrega
function toggleDireccion() {
    const tipoEntrega = document.getElementById('tipoEntrega').value;
    const divDireccion = document.getElementById('divDireccion');
    const inputDireccion = document.getElementById('direccionEntrega');

    if (tipoEntrega === 'DELIVERY') {
        divDireccion.style.display = 'block';
        inputDireccion.required = true;
    } else {
        divDireccion.style.display = 'none';
        inputDireccion.required = false;
        inputDireccion.value = ''; // Limpiar el valor
    }
}

// Validación antes de enviar
document.getElementById('formCompra').addEventListener('submit', function(e) {
    const tipoEntrega = document.getElementById('tipoEntrega').value;
    const direccion = document.getElementById('direccionEntrega').value;

    if (tipoEntrega === 'DELIVERY' && (!direccion || direccion.trim() === '')) {
        e.preventDefault();
        alert('⚠️ Debes especificar una dirección para delivery');
        return false;
    }
});
</script>

</body>
</html>