<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Gestión de Pedidos - Admin</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/gestion.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">
</head>
<body>

<div class="admin-header">
    <div class="container" style="max-width: 1200px; margin: 0 auto; padding: 0 20px;">
        <h1 style="margin: 0;"><i class="fas fa-clipboard-list"></i> Gestión de Pedidos</h1>
        <p style="margin: 5px 0 0 0; opacity: 0.9;">Administra y actualiza el estado de los pedidos</p>
    </div>
</div>

<div class="container" style="max-width: 1200px; margin: 0 auto; padding: 20px;">

    <!-- Mensajes -->
    <c:if test="${not empty mensaje}">
        <div class="alert alert-success">
            <i class="fas fa-check-circle"></i> ${mensaje}
        </div>
    </c:if>

    <c:if test="${not empty error}">
        <div class="alert alert-error">
            <i class="fas fa-exclamation-circle"></i> ${error}
        </div>
    </c:if>

    <!-- Filtros -->
    <div class="filter-pills">
        <button class="pill active" onclick="filtrar('TODOS')">
            Todos (<span id="count-todos">0</span>)
        </button>
        <button class="pill" onclick="filtrar('PENDIENTE')">
            Pendientes (<span id="count-pendiente">0</span>)
        </button>
        <button class="pill" onclick="filtrar('CONFIRMADO')">
            Confirmados (<span id="count-confirmado">0</span>)
        </button>
        <button class="pill" onclick="filtrar('EN_PREPARACION')">
            En Preparación (<span id="count-preparacion">0</span>)
        </button>
        <button class="pill" onclick="filtrar('LISTO_RECOJO')">
            Listos (<span id="count-listo">0</span>)
        </button>
        <button class="pill" onclick="filtrar('ENTREGADO')">
            Entregados (<span id="count-entregado">0</span>)
        </button>
    </div>

    <!-- Grid de pedidos -->
    <div class="pedidos-grid">
        <c:forEach var="pedido" items="${pedidos}">
            <div class="pedido-card" data-estado="${pedido.estado}">
                <div class="pedido-header">
                    <div class="pedido-id">#${pedido.idPedido}</div>
                    <span class="estado-badge estado-${pedido.estado}">
                        ${fn:replace(pedido.estado, '_', ' ')}
                    </span>
                </div>

                <div class="pedido-info">
                    <i class="fas fa-user"></i> ${pedido.cliente.nombres} ${pedido.cliente.apellidos}
                </div>
                <div class="pedido-info">
                    <i class="fas fa-calendar"></i> ${pedido.fechaPedido}
                </div>
                <div class="pedido-info">
                    <i class="fas fa-truck"></i> ${pedido.tipoEntrega == 'DELIVERY' ? 'Delivery' : 'Recojo en tienda'}
                </div>

                <div class="pedido-total">
                    Total: S/ <fmt:formatNumber value="${pedido.total}" pattern="#,##0.00"/>
                </div>

                <div style="display: flex; gap: 5px; flex-wrap: wrap; margin-top: 15px;">
                    <button class="btn-action btn-ver" onclick="verDetalle(${pedido.idPedido})">
                        <i class="fas fa-eye"></i> Ver
                    </button>
                    <c:if test="${pedido.estado == 'PENDIENTE'}">
                        <button class="btn-action btn-cambiar" onclick="cambiarEstado(${pedido.idPedido}, 'CONFIRMADO')">
                            <i class="fas fa-check"></i> Confirmar
                        </button>
                    </c:if>
                    <c:if test="${pedido.estado == 'CONFIRMADO'}">
                        <button class="btn-action btn-cambiar" onclick="cambiarEstado(${pedido.idPedido}, 'EN_PREPARACION')">
                            <i class="fas fa-clock"></i> Preparar
                        </button>
                    </c:if>
                    <c:if test="${pedido.estado == 'EN_PREPARACION'}">
                        <button class="btn-action btn-cambiar" onclick="cambiarEstado(${pedido.idPedido}, 'LISTO_RECOJO')">
                            <i class="fas fa-check-circle"></i> Listo
                        </button>
                    </c:if>
                    <c:if test="${pedido.estado == 'LISTO_RECOJO'}">
                        <button class="btn-action btn-cambiar" onclick="cambiarEstado(${pedido.idPedido}, 'ENTREGADO')">
                            <i class="fas fa-box"></i> Entregar
                        </button>
                    </c:if>
                    <c:if test="${pedido.estado != 'ENTREGADO' && pedido.estado != 'CANCELADO'}">
                        <button class="btn-action btn-cancelar" onclick="cancelarPedido(${pedido.idPedido})">
                            <i class="fas fa-times"></i>
                        </button>
                    </c:if>
                </div>
            </div>
        </c:forEach>
    </div>
</div>

<!-- MODAL DE DETALLE -->
<div id="modalDetalle" class="modal-detalle">
    <div class="modal-detalle-content">
        <div class="modal-header-detalle">
            <h2><i class="fas fa-file-invoice"></i> Detalle del Pedido <span id="modal-pedido-id"></span></h2>
            <span class="close-detalle" onclick="cerrarModalDetalle()">&times;</span>
        </div>

        <!-- Información del Cliente -->
        <div class="detalle-section">
            <h3><i class="fas fa-user"></i> Información del Cliente</h3>
            <div class="detalle-row">
                <div class="detalle-label">Cliente:</div>
                <div class="detalle-value" id="modal-cliente"></div>
            </div>
            <div class="detalle-row">
                <div class="detalle-label">Email:</div>
                <div class="detalle-value" id="modal-email"></div>
            </div>
            <div class="detalle-row">
                <div class="detalle-label">Teléfono/Usuario:</div>
                <div class="detalle-value" id="modal-usuario"></div>
            </div>
        </div>

        <!-- Información del Pedido -->
        <div class="detalle-section">
            <h3><i class="fas fa-info-circle"></i> Información del Pedido</h3>
            <div class="detalle-row">
                <div class="detalle-label">Estado:</div>
                <div class="detalle-value" id="modal-estado"></div>
            </div>
            <div class="detalle-row">
                <div class="detalle-label">Fecha:</div>
                <div class="detalle-value" id="modal-fecha"></div>
            </div>
            <div class="detalle-row">
                <div class="detalle-label">Tipo Entrega:</div>
                <div class="detalle-value" id="modal-tipo-entrega"></div>
            </div>
            <div class="detalle-row" id="row-direccion" style="display: none;">
                <div class="detalle-label">Dirección:</div>
                <div class="detalle-value" id="modal-direccion"></div>
            </div>
            <div class="detalle-row" id="row-observaciones" style="display: none;">
                <div class="detalle-label">Observaciones:</div>
                <div class="detalle-value" id="modal-observaciones"></div>
            </div>
        </div>

        <!-- Productos -->
        <div class="detalle-section">
            <h3><i class="fas fa-box-open"></i> Productos del Pedido</h3>
            <table class="productos-tabla">
                <thead>
                    <tr>
                        <th>Imagen</th>
                        <th>Producto</th>
                        <th>Precio</th>
                        <th>Cantidad</th>
                        <th>Subtotal</th>
                    </tr>
                </thead>
                <tbody id="modal-productos">
                    <!-- Se llena dinámicamente -->
                </tbody>
            </table>
        </div>

        <!-- Total -->
        <div class="total-box">
            <div class="total-label">TOTAL A PAGAR:</div>
            <div class="total-value" id="modal-total">S/ 0.00</div>
        </div>
    </div>
</div>

<script>
// Calcular contadores
document.addEventListener('DOMContentLoaded', function() {
    const cards = document.querySelectorAll('.pedido-card');
    const estados = ['PENDIENTE', 'CONFIRMADO', 'EN_PREPARACION', 'LISTO_RECOJO', 'ENTREGADO', 'CANCELADO'];

    document.getElementById('count-todos').textContent = cards.length;

    estados.forEach(estado => {
        const count = Array.from(cards).filter(c => c.dataset.estado === estado).length;
        const id = estado.toLowerCase().replace('_', '-');
        const el = document.getElementById('count-' + id);
        if (el) el.textContent = count;
    });
});

function filtrar(estado) {
    const cards = document.querySelectorAll('.pedido-card');
    const pills = document.querySelectorAll('.pill');

    pills.forEach(p => p.classList.remove('active'));
    event.target.closest('.pill').classList.add('active');

    cards.forEach(card => {
        card.style.display = estado === 'TODOS' || card.dataset.estado === estado ? 'block' : 'none';
    });
}

// VER DETALLE DEL PEDIDO
function verDetalle(id) {
    fetch('${pageContext.request.contextPath}/admin/pedidos/detalle/' + id)
        .then(response => response.json())
        .then(pedido => {
            // Información del pedido
            document.getElementById('modal-pedido-id').textContent = '#' + pedido.idPedido;
            document.getElementById('modal-cliente').textContent = pedido.cliente.nombres + ' ' + pedido.cliente.apellidos;
            document.getElementById('modal-email').textContent = pedido.cliente.email || 'No registrado';
            document.getElementById('modal-usuario').textContent = pedido.cliente.usuario;

            // Estado con badge
            const estadoTexto = pedido.estado.replace(/_/g, ' ');
            document.getElementById('modal-estado').innerHTML =
                '<span class="estado-badge estado-' + pedido.estado + '">' + estadoTexto + '</span>';

            document.getElementById('modal-fecha').textContent = new Date(pedido.fechaPedido).toLocaleString('es-PE');
            document.getElementById('modal-tipo-entrega').textContent =
                pedido.tipoEntrega === 'DELIVERY' ? '🚚 Delivery' : '🏪 Recojo en tienda';

            // Dirección (si es delivery)
            if (pedido.tipoEntrega === 'DELIVERY' && pedido.direccionEntrega) {
                document.getElementById('row-direccion').style.display = 'grid';
                document.getElementById('modal-direccion').textContent = pedido.direccionEntrega;
            } else {
                document.getElementById('row-direccion').style.display = 'none';
            }

            // Observaciones
            if (pedido.observaciones) {
                document.getElementById('row-observaciones').style.display = 'grid';
                document.getElementById('modal-observaciones').textContent = pedido.observaciones;
            } else {
                document.getElementById('row-observaciones').style.display = 'none';
            }

            // Productos
            const tbody = document.getElementById('modal-productos');
            tbody.innerHTML = '';

            pedido.detalles.forEach(detalle => {
                const tr = document.createElement('tr');
                tr.innerHTML = `
                    <td><img src="${detalle.producto.imagenUrl}" alt="${detalle.producto.nombre}"></td>
                    <td><strong>${detalle.producto.nombre}</strong></td>
                    <td>S/ ${detalle.precioUnitario.toFixed(2)}</td>
                    <td>${detalle.cantidad}</td>
                    <td><strong style="color: #ffc107;">S/ ${detalle.subtotal.toFixed(2)}</strong></td>
                `;
                tbody.appendChild(tr);
            });

            // Total
            document.getElementById('modal-total').textContent = 'S/ ' + pedido.total.toFixed(2);

            // Mostrar modal
            document.getElementById('modalDetalle').style.display = 'block';
        })
        .catch(error => {
            console.error('Error:', error);
            alert('Error al cargar los detalles del pedido');
        });
}

function cerrarModalDetalle() {
    document.getElementById('modalDetalle').style.display = 'none';
}

// Cerrar modal al hacer clic fuera
window.onclick = function(event) {
    const modal = document.getElementById('modalDetalle');
    if (event.target === modal) {
        cerrarModalDetalle();
    }
}

function cambiarEstado(id, nuevoEstado) {
    if (confirm('¿Cambiar estado del pedido #' + id + '?')) {
        fetch('${pageContext.request.contextPath}/admin/pedidos/cambiar-estado/' + id, {
            method: 'POST',
            headers: {'Content-Type': 'application/json'},
            body: JSON.stringify({estado: nuevoEstado})
        })
        .then(response => {
            if (response.ok) {
                const mensaje = document.createElement('div');
                mensaje.className = 'alert alert-success';
                mensaje.innerHTML = '<i class="fas fa-check-circle"></i> Estado actualizado exitosamente';
                mensaje.style.position = 'fixed';
                mensaje.style.top = '20px';
                mensaje.style.right = '20px';
                mensaje.style.zIndex = '9999';
                mensaje.style.minWidth = '300px';
                document.body.appendChild(mensaje);

                setTimeout(() => {
                    mensaje.remove();
                    location.reload();
                }, 1500);
            } else {
                alert('Error al cambiar estado');
            }
        })
        .catch(error => {
            console.error('Error:', error);
            alert('Error de conexión');
        });
    }
}

function cancelarPedido(id) {
    if (confirm('¿Cancelar este pedido? El stock será devuelto.')) {
        fetch('${pageContext.request.contextPath}/admin/pedidos/cancelar/' + id, {
            method: 'POST'
        })
        .then(response => {
            if (response.ok) {
                const mensaje = document.createElement('div');
                mensaje.className = 'alert alert-success';
                mensaje.innerHTML = '<i class="fas fa-check-circle"></i> Pedido cancelado exitosamente';
                mensaje.style.position = 'fixed';
                mensaje.style.top = '20px';
                mensaje.style.right = '20px';
                mensaje.style.zIndex = '9999';
                mensaje.style.minWidth = '300px';
                document.body.appendChild(mensaje);

                setTimeout(() => {
                    mensaje.remove();
                    location.reload();
                }, 1500);
            } else {
                alert('Error al cancelar pedido');
            }
        })
        .catch(error => {
            console.error('Error:', error);
            alert('Error de conexión');
        });
    }
}

// Ocultar alertas después de 5 segundos
setTimeout(function() {
    const alerts = document.querySelectorAll('.alert');
    alerts.forEach(alert => {
        alert.style.display = 'none';
    });
}, 5000);
</script>

</body>
</html>