<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt" %>

<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Pan y Miel - Productos</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <script src="https://kit.fontawesome.com/d9cdfd874a.js" crossorigin="anonymous"></script>
</head>
<body>
<header class="header">
    <div class="menu container" style="position:fixed;">
        <a href="${pageContext.request.contextPath}/index" class="logo">Pan y Miel</a>

        <input type="checkbox" id="menu" />
        <label for="menu">
            <img src="${pageContext.request.contextPath}/img/menu.png" class="menu-icono" alt="menú" />
        </label>

        <nav class="navbar" aria-label="Navegación principal">
            <ul>
                <li><a href="${pageContext.request.contextPath}/index">Inicio</a></li>
                <li><a href="${pageContext.request.contextPath}/servicios">Servicios</a></li>
                <li><a href="${pageContext.request.contextPath}/catalogo">Catálogo</a></li>
                <li><a href="${pageContext.request.contextPath}/producto">Producto</a></li>
                <li><a href="${pageContext.request.contextPath}/publicidad">Publicidad</a></li>
                <li><a href="${pageContext.request.contextPath}/contactanos">Contáctenos</a></li>
            </ul>
        </nav>

        <div style="display:flex; align-items:center; gap:12px;">

            <!-- ========== CARRITO ========== -->
            <c:if test="${not empty sessionScope.clienteLogueado or not empty sessionScope.adminLogueado}">
                <div class="submenu" style="position:relative;">
                    <img id="img-carrito" src="${pageContext.request.contextPath}/img/car.svg" alt="carrito"
                         style="cursor:pointer; width:32px;" />

                    <!-- Badge de cantidad -->
                    <c:if test="${not empty sessionScope.carrito}">
                        <span style="position:absolute; top:-5px; right:-5px; background:#fb9c15; color:white;
                                     border-radius:50%; width:20px; height:20px; display:flex; align-items:center;
                                     justify-content:center; font-size:12px; font-weight:700;">
                            ${fn:length(sessionScope.carrito)}
                        </span>
                    </c:if>

                    <div id="carrito" role="dialog" aria-label="Carrito de compras">
                        <c:choose>
                            <c:when test="${empty sessionScope.carrito}">
                                <div style="text-align:center; padding:30px 20px; color:#999;">
                                    <i class="fas fa-shopping-basket" style="font-size:40px; color:#ddd;"></i>
                                    <p style="margin-top:10px;">Tu carrito está vacío</p>
                                </div>
                            </c:when>
                            <c:otherwise>
                                <table id="lista-carrito" style="width:100%;">
                                    <thead>
                                        <tr>
                                            <th>Imagen</th>
                                            <th>Nombre</th>
                                            <th>Precio</th>
                                            <th>Cant.</th>
                                            <th></th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:set var="total" value="0"/>
                                        <c:forEach var="item" items="${sessionScope.carrito}">
                                            <tr>
                                                <td>
                                                    <img src="${item.value.imagen}" alt="${item.value.nombre}"
                                                         style="width:50px; height:50px; object-fit:cover; border-radius:6px;">
                                                </td>
                                                <td style="font-size:13px;">${item.value.nombre}</td>
                                                <td style="color:#fb9c15; font-weight:600;">
                                                    S/ <fmt:formatNumber value="${item.value.precio}" pattern="#,##0.00"/>
                                                </td>
                                                <td style="text-align:center;">${item.value.cantidad}</td>
                                                <td>
                                                    <form action="${pageContext.request.contextPath}/carrito/eliminar"
                                                          method="post" style="margin:0;">
                                                        <input type="hidden" name="idProducto" value="${item.key}">
                                                        <button type="submit" class="borrar"
                                                                style="background:#dc3545; border-radius:50%; padding:5px 10px;
                                                                       color:white; border:none; cursor:pointer; font-weight:800;">
                                                            ×
                                                        </button>
                                                    </form>
                                                </td>
                                            </tr>
                                            <c:set var="total" value="${total + item.value.subtotal}"/>
                                        </c:forEach>
                                    </tbody>
                                </table>

                                <div class="carrito-total" style="display:flex; justify-content:space-between;
                                            align-items:center; margin-top:12px; padding-top:12px;
                                            border-top:2px solid rgba(255,255,255,0.2);">
                                    <strong style="color:white;">Total:</strong>
                                    <span style="color:white; font-weight:700;">
                                        S/ <fmt:formatNumber value="${total}" pattern="#,##0.00"/>
                                    </span>
                                </div>

                                <div style="display:flex; gap:8px; margin-top:15px;">
                                    <form action="${pageContext.request.contextPath}/carrito/vaciar"
                                          method="post" style="flex:1; margin:0;">
                                        <button type="submit" class="btn-1"
                                                style="width:100%; background:#dc3545; padding:10px;">
                                            <i class="fas fa-trash"></i> Vaciar
                                        </button>
                                    </form>
                                    <a href="${pageContext.request.contextPath}/carrito/resumen"
                                       class="btn-1"
                                       style="flex:2; text-align:center; padding:10px; background:#28a745; color:white;">
                                        <i class="fas fa-shopping-cart"></i> Ir a Comprar
                                    </a>
                                </div>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </div>
            </c:if>

            <!-- ========== SESIÓN USUARIO ========== -->
            <div>
                <c:choose>
                    <c:when test="${not empty sessionScope.clienteLogueado}">
                        <div style="display:flex; align-items:center; gap:10px;">
                            <span style="color:#fb9c15; font-weight:600;">
                                👤 ${sessionScope.nombreCliente}
                            </span>
                            <a href="${pageContext.request.contextPath}/auth/logout"
                               class="btn-1" style="background:#dc3545; padding:8px 15px;">
                                Salir
                            </a>
                        </div>
                    </c:when>
                    <c:when test="${not empty sessionScope.adminLogueado}">
                        <div style="display:flex; align-items:center; gap:10px;">
                            <span style="color:#fb9c15; font-weight:600;">
                                🔑 ${sessionScope.nombreAdmin}
                            </span>
                            <a href="${pageContext.request.contextPath}/admin/dashboard"
                               class="btn-1" style="background:#17a2b8; padding:8px 15px;">
                                Panel Admin
                            </a>
                        </div>
                    </c:when>
                    <c:otherwise>
                        <a href="${pageContext.request.contextPath}/login" class="btn-1" id="login-btn">
                            Iniciar Sesión
                        </a>
                    </c:otherwise>
                </c:choose>
            </div>
        </div>
    </div>
</header>

<main class="products container" style="padding: 28px 12px;">
    <h2 style="text-align:center; margin-bottom:18px;">🍞 Nuestros Productos</h2>

    <!-- MENSAJES FLASH -->
    <c:if test="${not empty mensaje}">
        <div id="mensaje-carrito" class="mostrar"
             style="position:fixed; top:80px; right:20px; background:#28a745; color:white;
                    padding:15px 25px; border-radius:30px; font-weight:700; box-shadow:0 5px 15px rgba(40,167,69,0.5);
                    z-index:9999;">
            ${mensaje}
        </div>
    </c:if>
    <c:if test="${not empty error}">
        <div id="mensaje-carrito" class="mostrar"
             style="position:fixed; top:80px; right:20px; background:#dc3545; color:white;
                    padding:15px 25px; border-radius:30px; font-weight:700; box-shadow:0 5px 15px rgba(220,53,69,0.5);
                    z-index:9999;">
            ${error}
        </div>
    </c:if>

    <!-- BARRA DE FILTROS -->
    <div style="display:flex; gap:12px; justify-content:fixed; align-items:center; margin-bottom:18px; flex-wrap:wrap;">
        <!-- Búsqueda -->
        <form action="${pageContext.request.contextPath}/producto" method="get" style="display:flex; gap:8px;">
            <input id="buscarProducto" type="search" name="buscar" placeholder="Buscar producto..."
                   value="${busqueda}"
                   style="padding:10px; width:260px; border-radius:6px; border:1px solid #ddd;" />
            <button type="submit" class="btn-1">Buscar</button>
            <c:if test="${not empty busqueda}">
                <a href="${pageContext.request.contextPath}/producto" class="btn-1" style="background:#dc3545;">
                    Limpiar
                </a>
            </c:if>
        </form>
    </div>

    <!-- FILTROS DE CATEGORÍA -->
    <div class="filtro-productos" style="display:flex; justify-content:center; gap:10px; margin-bottom:20px; flex-wrap:wrap;">
        <a href="${pageContext.request.contextPath}/producto"
           class="btn-1 filtro-btn ${empty categoriaSeleccionada ? 'activo' : ''}">
            Todos (${fn:length(productos)})
        </a>

        <c:forEach var="cat" items="${categorias}">
            <c:set var="conteo" value="0"/>
            <c:forEach var="p" items="${productos}">
                <c:if test="${p.categoria.idCategoria eq cat.idCategoria}">
                    <c:set var="conteo" value="${conteo + 1}"/>
                </c:if>
            </c:forEach>

            <a href="${pageContext.request.contextPath}/producto?categoria=${cat.idCategoria}"
               class="btn-1 filtro-btn ${categoriaSeleccionada eq cat.idCategoria ? 'activo' : ''}">
                ${cat.nombre} (${conteo})
            </a>
        </c:forEach>
    </div>

    <!-- GRID DE PRODUCTOS -->
    <div class="box-container" id="lista-1">
        <c:choose>
            <c:when test="${empty productos}">
                <div style="grid-column:1/-1; text-align:center; padding:60px 20px;">
                    <i class="fas fa-box-open" style="font-size:80px; color:#ddd;"></i>
                    <p style="margin-top:20px; color:#666; font-size:18px;">
                        No hay productos disponibles
                    </p>
                </div>
            </c:when>
            <c:otherwise>
                <c:forEach var="p" items="${productos}">
                    <div class="box" role="article"
                         data-categoria="${fn:trim(fn:toLowerCase(p.categoria.nombre))}"
                         data-id="${p.idProducto}"
                         data-nombre="${p.nombre}"
                         data-precio="${p.precio}"
                         data-descripcion="${fn:escapeXml(p.descripcion)}"
                         data-imagen="${p.imagenUrl}">

                        <img src="${p.imagenUrl}" alt="${p.nombre}" loading="lazy" />

                        <div class="product-txt">
                            <h3>${p.nombre}</h3>
                            <p class="precio">S/ <fmt:formatNumber value="${p.precio}" pattern="#,##0.00"/></p>
                            <p style="font-size:14px; color:#666; min-height:40px;">
                                ${fn:substring(p.descripcion, 0, 60)}
                                <c:if test="${fn:length(p.descripcion) > 60}">...</c:if>
                            </p>
                        </div>

                        <!-- Botones -->
                        <c:choose>
                            <c:when test="${p.stock > 0}">
                                <c:choose>
                                    <c:when test="${not empty sessionScope.clienteLogueado or not empty sessionScope.adminLogueado}">
                                        <button type="button" class="btn-3 abrir-modal-cantidad"
                                                data-id="${p.idProducto}"
                                                data-nombre="${fn:escapeXml(p.nombre)}"
                                                data-precio="${p.precio}"
                                                data-imagen="${p.imagenUrl}"
                                                data-stock="${p.stock}">
                                            <i class="fas fa-cart-plus"></i> Agregar
                                        </button>
                                    </c:when>
                                    <c:otherwise>
                                        <a href="${pageContext.request.contextPath}/login" class="btn-3"
                                           style="display:block; text-align:center; margin-bottom:8px;">
                                            <i class="fas fa-sign-in-alt"></i> Iniciar sesión
                                        </a>
                                    </c:otherwise>
                                </c:choose>
                            </c:when>
                            <c:otherwise>
                                <button class="btn-3" disabled style="background:#999; cursor:not-allowed;">
                                    <i class="fas fa-times-circle"></i> Sin stock
                                </button>
                            </c:otherwise>
                        </c:choose>
                    </div>
                </c:forEach>
            </c:otherwise>
        </c:choose>
    </div>
</main>

<footer>
    <div class="barra-footer">
        <div class="footer-container">
            <div class="footer-logo">
                <img src="${pageContext.request.contextPath}/img/logo pan.webp" class="logo-footer" alt="Logo" />
                <p>Pan y Miel, saborea el buen saber jaujino</p>
            </div>
            <div>
                <h4>VENTAS</h4>
                <ul>
                    <li>Panadería</li>
                    <li>Tortas</li>
                    <li>Miel</li>
                </ul>
            </div>
            <div>
                <h4>Datos de contacto</h4>
                <ul>
                    <li>panymielp@gmail.com</li>
                    <li>924606154</li>
                    <li>Av. sin número 555<br />Junín - Perú</li>
                </ul>
            </div>
            <div>
                <h4>Redes Sociales</h4>
                <div class="redes">
                    <a href="#"><i class="fab fa-facebook"></i></a>
                    <a href="#"><i class="fab fa-twitter"></i></a>
                    <a href="#"><i class="fab fa-instagram"></i></a>
                </div>
            </div>
        </div>
    </div>
    <div class="footer-copy">© PAN Y MIEL - 2025</div>
</footer>

<!-- Modal para seleccionar cantidad -->
<div id="modalCantidad" class="modal" role="dialog" aria-modal="true" aria-hidden="true">
    <div class="modal-content" style="max-width:500px;">
        <span class="close" onclick="cerrarModalCantidad()">&times;</span>

        <div style="text-align:center;">
            <img id="modal-producto-imagen" src="" alt=""
                 style="width:100%; max-height:250px; object-fit:cover; border-radius:10px; margin-bottom:20px;" />

            <h3 id="modal-producto-nombre" style="color:#fb9c15; margin-bottom:10px; font-size:22px;"></h3>

            <p id="modal-producto-precio"
               style="font-weight:700; color:#333; font-size:26px; margin-bottom:25px;"></p>

            <p style="color:#666; margin-bottom:20px;">Selecciona la cantidad:</p>

            <!-- Control de cantidad -->
            <div style="display:flex; align-items:center; justify-content:center; gap:20px; margin-bottom:25px;">
                <button type="button" onclick="disminuirCantidad()"
                        class="btn-1"
                        style="width:50px; height:50px; font-size:24px; padding:0; border-radius:50%;">
                    −
                </button>

                <input type="number" id="cantidadProducto" value="1" min="1"
                       style="width:80px; height:50px; text-align:center; font-size:24px; font-weight:700;
                              border:2px solid #fb9c15; border-radius:10px; color:#fb9c15;"
                       onchange="validarCantidad()" />

                <button type="button" onclick="aumentarCantidad()"
                        class="btn-1"
                        style="width:50px; height:50px; font-size:24px; padding:0; border-radius:50%;">
                    +
                </button>
            </div>

            <p style="color:#999; font-size:14px; margin-bottom:25px;">
                Stock disponible: <strong id="modal-producto-stock" style="color:#28a745;">0</strong>
            </p>

            <!-- Formulario para agregar -->
            <form id="formAgregarCarrito"
                  action="${pageContext.request.contextPath}/carrito/agregar"
                  method="post">
                <input type="hidden" name="idProducto" id="productoIdInput" value="">
                <input type="hidden" name="cantidad" id="cantidadInput" value="1">

                <button type="submit" class="btn-1"
                        style="width:100%; padding:15px; font-size:18px; background:#28a745;">
                    <i class="fas fa-cart-plus"></i> Agregar al Carrito
                </button>
            </form>
        </div>
    </div>
</div>

<!-- Script para modal de cantidad -->
<script>
let stockMaximo = 0;

// Abrir modal de cantidad
document.addEventListener('DOMContentLoaded', function() {
    const botonesAgregar = document.querySelectorAll('.abrir-modal-cantidad');

    botonesAgregar.forEach(btn => {
        btn.addEventListener('click', function() {
            const id = this.dataset.id;
            const nombre = this.dataset.nombre;
            const precio = parseFloat(this.dataset.precio);
            const imagen = this.dataset.imagen;
            const stock = parseInt(this.dataset.stock);

            // Guardar stock máximo
            stockMaximo = stock;

            // Llenar modal
            document.getElementById('modal-producto-imagen').src = imagen;
            document.getElementById('modal-producto-nombre').textContent = nombre;
            document.getElementById('modal-producto-precio').textContent = 'S/ ' + precio.toFixed(2);
            document.getElementById('modal-producto-stock').textContent = stock;
            document.getElementById('productoIdInput').value = id;
            document.getElementById('cantidadProducto').value = 1;
            document.getElementById('cantidadInput').value = 1;
            document.getElementById('cantidadProducto').max = stock;

            // Mostrar modal
            document.getElementById('modalCantidad').style.display = 'flex';
        });
    });
});

function cerrarModalCantidad() {
    document.getElementById('modalCantidad').style.display = 'none';
    document.getElementById('cantidadProducto').value = 1;
}

function aumentarCantidad() {
    let input = document.getElementById('cantidadProducto');
    let cantidad = parseInt(input.value) || 1;

    if (cantidad < stockMaximo) {
        cantidad++;
        input.value = cantidad;
        document.getElementById('cantidadInput').value = cantidad;
    }
}

function disminuirCantidad() {
    let input = document.getElementById('cantidadProducto');
    let cantidad = parseInt(input.value) || 1;

    if (cantidad > 1) {
        cantidad--;
        input.value = cantidad;
        document.getElementById('cantidadInput').value = cantidad;
    }
}

function validarCantidad() {
    let input = document.getElementById('cantidadProducto');
    let cantidad = parseInt(input.value) || 1;

    if (cantidad < 1) {
        cantidad = 1;
    } else if (cantidad > stockMaximo) {
        cantidad = stockMaximo;
        alert('Stock máximo disponible: ' + stockMaximo);
    }

    input.value = cantidad;
    document.getElementById('cantidadInput').value = cantidad;
}

// Cerrar modal al hacer click fuera
window.addEventListener('click', function(e) {
    const modal = document.getElementById('modalCantidad');
    if (e.target === modal) {
        cerrarModalCantidad();
    }
});

// Ocultar mensajes después de 3 segundos
setTimeout(function() {
    var mensaje = document.getElementById('mensaje-carrito');
    if (mensaje) {
        mensaje.style.display = 'none';
    }
}, 3000);
</script>

</body>
</html>