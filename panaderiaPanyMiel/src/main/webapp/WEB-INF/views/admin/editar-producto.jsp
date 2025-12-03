<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Editar Producto - Admin</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/editproductos.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">

</head>
<body>

<div class="admin-header">
    <div class="container" style="max-width: 1200px; margin: 0 auto; padding: 0 20px;">
        <h1 style="margin: 0;"><i class="fas fa-edit"></i> Editar Producto</h1>
        <p style="margin: 5px 0 0 0; opacity: 0.9;">Modifica los datos del producto</p>
    </div>
</div>

<div class="edit-container">

    <!-- Mensajes -->
    <c:if test="${not empty error}">
        <div style="background:#f8d7da; color:#721c24; padding:15px; border-radius:8px; margin-bottom:20px;">
            ${error}
        </div>
    </c:if>

    <form action="${pageContext.request.contextPath}/admin/productos/actualizar/${producto.idProducto}"
          method="POST"
          id="formEditar">

        <div class="form-grid">
            <!-- Nombre -->
            <div class="form-group">
                <label>Nombre del Producto *</label>
                <input type="text"
                       name="nombre"
                       value="${producto.nombre}"
                       required>
            </div>

            <!-- Categoría -->
            <div class="form-group">
                <label>Categoría *</label>
                <select name="idCategoria" required>
                    <c:forEach var="cat" items="${categorias}">
                        <option value="${cat.idCategoria}"
                                ${producto.categoria.idCategoria == cat.idCategoria ? 'selected' : ''}>
                            ${cat.nombre}
                        </option>
                    </c:forEach>
                </select>
            </div>

            <!-- Precio -->
            <div class="form-group">
                <label>Precio (S/) *</label>
                <input type="number"
                       step="0.01"
                       name="precio"
                       value="${producto.precio}"
                       required>
            </div>

            <!-- Stock -->
            <div class="form-group">
                <label>Stock *</label>
                <input type="number"
                       name="stock"
                       value="${producto.stock}"
                       required>
            </div>

            <!-- Descripción -->
            <div class="form-group full-width">
                <label>Descripción</label>
                <textarea name="descripcion"
                          rows="3">${producto.descripcion}</textarea>
            </div>

            <!-- Imagen del Producto -->
            <div class="form-group full-width">
                <label>Imagen del Producto</label>

                <!-- Opciones -->
                <div style="display: flex; gap: 15px; margin-bottom: 15px;">
                    <div onclick="seleccionarOpcion('archivo')" id="opcionArchivo"
                         style="flex: 1; padding: 15px; border: 2px dashed #ddd; border-radius: 8px; text-align: center; cursor: pointer;">
                        <i class="fas fa-upload" style="font-size: 2rem; color: #667eea;"></i>
                        <p style="margin: 0;">Subir desde PC</p>
                    </div>
                    <div onclick="seleccionarOpcion('url')" id="opcionUrl"
                         style="flex: 1; padding: 15px; border: 2px dashed #ddd; border-radius: 8px; text-align: center; cursor: pointer;">
                        <i class="fas fa-link" style="font-size: 2rem; color: #667eea;"></i>
                        <p style="margin: 0;">Link de imagen</p>
                    </div>
                </div>

                <!-- Input archivo -->
                <div id="contenedorArchivo" style="display: none;">
                    <input type="file" id="imagenFile" accept="image/*" onchange="convertirBase64()">
                </div>

                <!-- Input URL -->
                <div id="contenedorUrl" style="display: none;">
                    <input type="text" id="imagenUrlInput" placeholder="https://ejemplo.com/imagen.jpg"
                           value="${producto.imagenUrl}" onchange="previsualizarUrl()">
                </div>

                <input type="hidden" name="imagenUrl" id="imagenUrlHidden" value="${producto.imagenUrl}">

                <img id="previewImg"
                     src="${producto.imagenUrl}"
                     alt="Preview"
                     class="preview-imagen">
            </div>

            <!-- Estado -->
            <div class="form-group">
                <label>Estado *</label>
                <select name="estado" required>
                    <option value="DISPONIBLE" ${producto.estado == 'DISPONIBLE' ? 'selected' : ''}>
                        Disponible
                    </option>
                    <option value="AGOTADO" ${producto.estado == 'AGOTADO' ? 'selected' : ''}>
                        Agotado
                    </option>
                    <option value="INACTIVO" ${producto.estado == 'INACTIVO' ? 'selected' : ''}>
                        Inactivo
                    </option>
                </select>
            </div>
        </div>

        <!-- Botones -->
        <div class="btn-group">
            <a href="${pageContext.request.contextPath}/admin/productos"
               class="btn btn-cancelar">
                <i class="fas fa-times"></i> Cancelar
            </a>
            <button type="submit" class="btn btn-guardar">
                <i class="fas fa-save"></i> Guardar Cambios
            </button>
        </div>
    </form>
</div>

<script>
let opcionSeleccionada = 'url';

function seleccionarOpcion(opcion) {
    opcionSeleccionada = opcion;

    document.getElementById('opcionArchivo').style.borderColor = opcion === 'archivo' ? '#667eea' : '#ddd';
    document.getElementById('opcionUrl').style.borderColor = opcion === 'url' ? '#667eea' : '#ddd';

    if (opcion === 'archivo') {
        document.getElementById('contenedorArchivo').style.display = 'block';
        document.getElementById('contenedorUrl').style.display = 'none';
    } else {
        document.getElementById('contenedorArchivo').style.display = 'none';
        document.getElementById('contenedorUrl').style.display = 'block';
    }
}

function convertirBase64() {
    const fileInput = document.getElementById('imagenFile');
    const preview = document.getElementById('previewImg');
    const hiddenInput = document.getElementById('imagenUrlHidden');

    if (fileInput.files && fileInput.files[0]) {
        const reader = new FileReader();
        reader.onload = function(e) {
            preview.src = e.target.result;
            hiddenInput.value = e.target.result;
        };
        reader.readAsDataURL(fileInput.files[0]);
    }
}

function previsualizarUrl() {
    const urlInput = document.getElementById('imagenUrlInput');
    const preview = document.getElementById('previewImg');
    const hiddenInput = document.getElementById('imagenUrlHidden');

    if (urlInput.value) {
        preview.src = urlInput.value;
        hiddenInput.value = urlInput.value;
    }
}

// Inicializar con URL por defecto
window.onload = function() {
    seleccionarOpcion('url');
};
</script>

</body>
</html>