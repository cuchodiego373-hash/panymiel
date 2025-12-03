<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Gestión de Productos - Admin</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/modificar.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">

</head>
<body>

<div class="admin-header">
    <div class="container" style="max-width: 1200px; margin: 0 auto; padding: 0 20px;">
        <h1 style="margin: 0;"><i class="fas fa-boxes"></i> Gestión de Productos</h1>
        <p style="margin: 5px 0 0 0; opacity: 0.9;">Administra tu inventario de forma rápida y sencilla</p>
    </div>
</div>

<div class="container" style="max-width: 1200px; margin: 0 auto; padding: 0 20px 50px;">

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

    <!-- Estadísticas -->
    <div class="stats-grid">
        <div class="stat-card">
            <i class="fas fa-box"></i>
            <div class="stat-value" id="totalProductos">0</div>
            <div class="stat-label">Total Productos</div>
        </div>
        <div class="stat-card">
            <i class="fas fa-check-circle"></i>
            <div class="stat-value" id="disponibles">0</div>
            <div class="stat-label">Disponibles</div>
        </div>
        <div class="stat-card">
            <i class="fas fa-exclamation-triangle"></i>
            <div class="stat-value" id="agotados">0</div>
            <div class="stat-label">Agotados</div>
        </div>
        <div class="stat-card">
            <i class="fas fa-dollar-sign"></i>
            <div class="stat-value" id="valorTotal">S/ 0</div>
            <div class="stat-label">Valor Inventario</div>
        </div>
    </div>

    <!-- Botón para crear producto -->
    <div style="text-align: right; margin-bottom: 20px;">
        <button onclick="mostrarFormularioCrear()" style="padding: 12px 30px; background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white; border: none; border-radius: 25px; cursor: pointer; font-size: 16px; font-weight: 600;">
            <i class="fas fa-plus"></i> Crear Nuevo Producto
        </button>
    </div>

    <!-- Formulario de crear -->
    <div id="formCrear" style="display: none; background: white; padding: 30px; border-radius: 15px; box-shadow: 0 4px 15px rgba(0,0,0,0.1); margin-bottom: 30px;">
        <h3 style="margin-bottom: 20px; color: #333;">➕ Crear Nuevo Producto</h3>
        <form action="${pageContext.request.contextPath}/admin/productos/crear" method="POST">
            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 15px;">
                <div>
                    <label style="display: block; margin-bottom: 5px; font-weight: 600;">Nombre *</label>
                    <input type="text" name="nombre" required style="width: 100%; padding: 10px; border: 1px solid #ddd; border-radius: 6px;">
                </div>
                <div>
                    <label style="display: block; margin-bottom: 5px; font-weight: 600;">Categoría *</label>
                    <select name="idCategoria" required style="width: 100%; padding: 10px; border: 1px solid #ddd; border-radius: 6px;">
                        <option value="">Seleccione...</option>
                        <c:forEach var="cat" items="${categorias}">
                            <option value="${cat.idCategoria}">${cat.nombre}</option>
                        </c:forEach>
                    </select>
                </div>
                <div>
                    <label style="display: block; margin-bottom: 5px; font-weight: 600;">Precio (S/) *</label>
                    <input type="number" step="0.01" name="precio" required style="width: 100%; padding: 10px; border: 1px solid #ddd; border-radius: 6px;" min="0">
                </div>
                <div>
                    <label style="display: block; margin-bottom: 5px; font-weight: 600;">Stock *</label>
                    <input type="number" name="stock" required style="width: 100%; padding: 10px; border: 1px solid #ddd; border-radius: 6px;" min="0">
                </div>
                <div style="grid-column: 1 / -1;">
                    <label style="display: block; margin-bottom: 5px; font-weight: 600;">Descripción</label>
                    <textarea name="descripcion" rows="3" style="width: 100%; padding: 10px; border: 1px solid #ddd; border-radius: 6px;"></textarea>
                </div>

                <!-- IMAGEN CON 2 OPCIONES -->
                <div style="grid-column: 1 / -1;">
                    <label style="display: block; margin-bottom: 10px; font-weight: 600;">Imagen del Producto *</label>

                    <!-- Opciones -->
                    <div class="upload-options">
                        <div class="upload-option active" id="opcionPC" onclick="cambiarOpcion('pc')">
                            <i class="fas fa-upload"></i>
                            <strong>Subir desde PC</strong>
                            <small style="display: block; color: #666;">Selecciona una imagen</small>
                        </div>
                        <div class="upload-option" id="opcionURL" onclick="cambiarOpcion('url')">
                            <i class="fas fa-link"></i>
                            <strong>Link de imagen</strong>
                            <small style="display: block; color: #666;">Pega una URL</small>
                        </div>
                    </div>

                    <!-- Input PC (visible por defecto) -->
                    <div id="inputPC" style="display: block;">
                        <input type="file" id="imagenFile" accept="image/*" onchange="subirImagen()"
                               style="width: 100%; padding: 10px; border: 1px solid #ddd; border-radius: 6px;">
                    </div>

                    <!-- Input URL (oculto por defecto) -->
                    <div id="inputURL" style="display: none;">
                        <input type="text" id="imagenUrlInput" placeholder="https://ejemplo.com/imagen.jpg"
                               onchange="previsualizarURL()"
                               style="width: 100%; padding: 10px; border: 1px solid #ddd; border-radius: 6px;">
                    </div>

                    <!-- Campo oculto que se envía -->
                    <input type="hidden" name="imagenUrl" id="imagenUrlHidden" required>

                    <!-- Preview -->
                    <div id="previewContainer" style="display: none; margin-top: 15px; text-align: center;">
                        <img id="previewImg" src="" alt="Preview"
                             style="max-width: 250px; max-height: 250px; border-radius: 8px; box-shadow: 0 2px 10px rgba(0,0,0,0.1);">
                        <p id="imagenInfo" style="margin-top: 10px; color: #666; font-size: 14px;"></p>
                    </div>
                </div>

                <div>
                    <label style="display: block; margin-bottom: 5px; font-weight: 600;">Estado *</label>
                    <select name="estado" required style="width: 100%; padding: 10px; border: 1px solid #ddd; border-radius: 6px;">
                        <option value="DISPONIBLE">Disponible</option>
                        <option value="AGOTADO">Agotado</option>
                        <option value="INACTIVO">Inactivo</option>
                    </select>
                </div>
            </div>
            <div style="margin-top: 20px; display: flex; gap: 10px;">
                <button type="submit" style="flex: 1; padding: 12px; background: #28a745; color: white; border: none; border-radius: 8px; cursor: pointer; font-weight: 600;">
                    <i class="fas fa-save"></i> Guardar Producto
                </button>
                <button type="button" onclick="ocultarFormularioCrear()" style="padding: 12px 30px; background: #dc3545; color: white; border: none; border-radius: 8px; cursor: pointer; font-weight: 600;">
                    <i class="fas fa-times"></i> Cancelar
                </button>
            </div>
        </form>
    </div>

    <!-- Barra de búsqueda -->
    <div class="search-bar">
        <input type="text" id="searchInput" placeholder="🔍 Buscar producto...">
        <select id="filterCategoria">
            <option value="">Todas las categorías</option>
            <c:forEach var="cat" items="${categorias}">
                <option value="${cat.nombre}">${cat.nombre}</option>
            </c:forEach>
        </select>
        <select id="filterEstado">
            <option value="">Todos los estados</option>
            <option value="DISPONIBLE">Disponibles</option>
            <option value="AGOTADO">Agotados</option>
            <option value="INACTIVO">Inactivos</option>
        </select>
    </div>

    <!-- Grid de productos -->
    <div class="product-grid" id="productGrid">
        <c:forEach var="p" items="${productos}">
            <div class="product-card" data-categoria="${p.categoria.nombre}" data-estado="${p.estado}">
                <img src="${pageContext.request.contextPath}${p.imagenUrl}" alt="${p.nombre}" class="product-img">
                <div class="product-info">
                    <div class="product-title">${p.nombre}</div>
                    <div class="product-price">S/ ${p.precio}</div>
                    <div class="product-meta">
                        <span><i class="fas fa-layer-group"></i> ${p.categoria.nombre}</span>
                        <span><i class="fas fa-boxes"></i> Stock: ${p.stock}</span>
                    </div>
                    <div style="margin-bottom: 15px;">
                        <c:choose>
                            <c:when test="${p.estado == 'DISPONIBLE'}">
                                <span class="badge badge-success">✓ Disponible</span>
                            </c:when>
                            <c:when test="${p.estado == 'AGOTADO'}">
                                <span class="badge badge-warning">⚠ Agotado</span>
                            </c:when>
                            <c:otherwise>
                                <span class="badge badge-danger">✗ Inactivo</span>
                            </c:otherwise>
                        </c:choose>
                    </div>
                    <div class="btn-group">
                        <button class="btn-icon btn-edit" onclick="editarProducto(${p.idProducto})">
                            <i class="fas fa-edit"></i> Editar
                        </button>
                        <button class="btn-icon btn-delete" onclick="eliminarProducto(${p.idProducto}, '${p.nombre}')">
                            <i class="fas fa-trash"></i>
                        </button>
                    </div>
                </div>
            </div>
        </c:forEach>
    </div>
</div>

<script>
let opcionActual = 'pc';

// Cambiar entre PC y URL
function cambiarOpcion(opcion) {
    opcionActual = opcion;

    // Actualizar estilos
    document.getElementById('opcionPC').classList.remove('active');
    document.getElementById('opcionURL').classList.remove('active');

    if (opcion === 'pc') {
        document.getElementById('opcionPC').classList.add('active');
        document.getElementById('inputPC').style.display = 'block';
        document.getElementById('inputURL').style.display = 'none';
    } else {
        document.getElementById('opcionURL').classList.add('active');
        document.getElementById('inputPC').style.display = 'none';
        document.getElementById('inputURL').style.display = 'block';
    }

    // Limpiar preview
    document.getElementById('previewContainer').style.display = 'none';
    document.getElementById('imagenUrlHidden').value = '';
}

// Subir imagen desde PC
function subirImagen() {
    const file = document.getElementById('imagenFile').files[0];
    if (!file) return;

    const formData = new FormData();
    formData.append('file', file);

    // Mostrar loading
    document.getElementById('imagenInfo').textContent = '⏳ Subiendo imagen...';
    document.getElementById('previewContainer').style.display = 'block';

    fetch('${pageContext.request.contextPath}/admin/productos/upload-imagen', {
        method: 'POST',
        body: formData
    })
    .then(r => r.json())
    .then(data => {
        if (data.url) {
            document.getElementById('imagenUrlHidden').value = data.url;
            document.getElementById('previewImg').src = '${pageContext.request.contextPath}' + data.url;
            document.getElementById('imagenInfo').textContent = '✅ Imagen subida correctamente';
        } else {
            alert('Error: ' + data.error);
            document.getElementById('previewContainer').style.display = 'none';
        }
    })
    .catch(error => {
        alert('Error al subir imagen');
        console.error(error);
        document.getElementById('previewContainer').style.display = 'none';
    });
}

// Previsualizar URL
function previsualizarURL() {
    const url = document.getElementById('imagenUrlInput').value;
    if (!url) return;

    document.getElementById('imagenUrlHidden').value = url;
    document.getElementById('previewImg').src = url;
    document.getElementById('imagenInfo').textContent = '🔗 Usando URL externa';
    document.getElementById('previewContainer').style.display = 'block';

    // Validar si carga
    document.getElementById('previewImg').onerror = function() {
        alert('❌ No se pudo cargar la imagen. Verifica la URL.');
        document.getElementById('previewContainer').style.display = 'none';
    };
}

// Mostrar/ocultar formulario
function mostrarFormularioCrear() {
    document.getElementById('formCrear').style.display = 'block';
    window.scrollTo({ top: 0, behavior: 'smooth' });
}

function ocultarFormularioCrear() {
    document.getElementById('formCrear').style.display = 'none';
}

// Calcular estadísticas
document.addEventListener('DOMContentLoaded', function() {
    const productos = document.querySelectorAll('.product-card');
    let total = productos.length;
    let disponibles = 0;
    let agotados = 0;
    let valorTotal = 0;

    productos.forEach(card => {
        const estado = card.dataset.estado;
        const precio = parseFloat(card.querySelector('.product-price').textContent.replace('S/ ', ''));
        const stockText = card.querySelector('.product-meta span:last-child').textContent;
        const stock = parseInt(stockText.match(/\d+/)[0]);

        if (estado === 'DISPONIBLE') disponibles++;
        if (estado === 'AGOTADO') agotados++;
        valorTotal += precio * stock;
    });

    document.getElementById('totalProductos').textContent = total;
    document.getElementById('disponibles').textContent = disponibles;
    document.getElementById('agotados').textContent = agotados;
    document.getElementById('valorTotal').textContent = 'S/ ' + valorTotal.toFixed(2);
});

// Filtros
const searchInput = document.getElementById('searchInput');
const filterCategoria = document.getElementById('filterCategoria');
const filterEstado = document.getElementById('filterEstado');

function aplicarFiltros() {
    const busqueda = searchInput.value.toLowerCase();
    const categoria = filterCategoria.value;
    const estado = filterEstado.value;

    document.querySelectorAll('.product-card').forEach(card => {
        const nombre = card.querySelector('.product-title').textContent.toLowerCase();
        const cardCategoria = card.dataset.categoria;
        const cardEstado = card.dataset.estado;

        const matchBusqueda = nombre.includes(busqueda);
        const matchCategoria = !categoria || cardCategoria === categoria;
        const matchEstado = !estado || cardEstado === estado;

        card.style.display = matchBusqueda && matchCategoria && matchEstado ? 'block' : 'none';
    });
}

searchInput.addEventListener('input', aplicarFiltros);
filterCategoria.addEventListener('change', aplicarFiltros);
filterEstado.addEventListener('change', aplicarFiltros);

function editarProducto(id) {
    window.location.href = '${pageContext.request.contextPath}/admin/productos/editar/' + id;
}

function eliminarProducto(id, nombre) {
    if (confirm('¿Eliminar "' + nombre + '"?')) {
        fetch('${pageContext.request.contextPath}/admin/productos/eliminar/' + id, {
            method: 'DELETE'
        })
        .then(r => {
            if (r.ok) {
                alert('✅ Producto eliminado');
                location.reload();
            } else {
                alert('Error al eliminar');
            }
        });
    }
}

// Ocultar alertas después de 5 segundos
setTimeout(() => {
    document.querySelectorAll('.alert').forEach(a => a.remove());
}, 5000);
</script>

</body>
</html>