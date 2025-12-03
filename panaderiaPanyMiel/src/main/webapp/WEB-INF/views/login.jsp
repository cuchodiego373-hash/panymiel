<%@ page contentType="text/html; charset=UTF-8" %>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c" %>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>Login / Registro - Panadería</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/login.css">
</head>
<body>

<div class="container">

    <!-- Mensajes de error/éxito -->
    <c:if test="${not empty error}">
        <div class="alert alert-error">${error}</div>
    </c:if>

    <c:if test="${not empty mensaje}">
        <div class="alert alert-success">${mensaje}</div>
    </c:if>

    <!-- FORMULARIOS -->
    <c:choose>
        <c:when test="${form == 'register'}">
            <!-- FORMULARIO DE REGISTRO (SOLO CLIENTES) -->
            <h2>📝 Registro de Cliente</h2>

            <form action="${pageContext.request.contextPath}/auth/register" method="post">
                <div class="input-group">
                    <label>Nombres</label>
                    <input type="text" name="nombres" placeholder="Ej: Juan Carlos" required>
                </div>
                <div class="input-group">
                    <label>Apellidos</label>
                    <input type="text" name="apellidos" placeholder="Ej: García López" required>
                </div>
                <div class="input-group">
                    <label>Usuario</label>
                    <input type="text" name="usuario" placeholder="Ej: jgarcia" required minlength="3">
                </div>
                <div class="input-group">
                    <label>Correo Electrónico (opcional)</label>
                    <input type="email" name="email" placeholder="Ej: juan@email.com">
                </div>
                <div class="input-group">
                    <label>Dirección (opcional)</label>
                    <input type="text" name="direccion" placeholder="Ej: Av. Los Héroes 123">
                </div>
                <div class="input-group">
                    <label>Contraseña</label>
                    <input type="password" name="password" placeholder="Mínimo 4 caracteres" required minlength="4">
                </div>
                <button type="submit" class="btn-submit">Registrar</button>
            </form>

            <div class="switch-form">
                ¿Ya tienes cuenta? <a href="${pageContext.request.contextPath}/login?form=login">Iniciar sesión</a>
            </div>

        </c:when>

        <c:otherwise>
            <!-- FORMULARIO DE LOGIN (CLIENTE O ADMIN) -->
            <h2>🔐 Iniciar Sesión</h2>

            <!-- Selector de tipo de usuario -->
            <div class="tipo-usuario">
                <button type="button" class="activo" onclick="seleccionarRol('cliente', this)">
                    👤 Cliente
                </button>
                <button type="button" onclick="seleccionarRol('admin', this)">
                    🔑 Administrador
                </button>
            </div>

            <form action="${pageContext.request.contextPath}/auth/login" method="post">
                <!-- Campo oculto para enviar el rol -->
                <input type="hidden" name="rol" id="rol-seleccionado" value="cliente">

                <div class="input-group">
                    <label>Usuario</label>
                    <input type="text" name="usuario" placeholder="Ingresa tu usuario" required>
                </div>
                <div class="input-group">
                    <label>Contraseña</label>
                    <input type="password" name="password" placeholder="Ingresa tu contraseña" required>
                </div>
                <button type="submit" class="btn-submit">Ingresar</button>
            </form>

            <div class="switch-form">
                ¿No tienes cuenta? <a href="${pageContext.request.contextPath}/login?form=register">Regístrate como cliente</a>
            </div>

        </c:otherwise>
    </c:choose>

</div>

<!-- Script para cambiar entre Cliente/Admin en login -->
<script>
function seleccionarRol(rol, boton) {
    // Actualizar campo oculto
    document.getElementById('rol-seleccionado').value = rol;

    // Remover clase 'activo' de todos los botones
    var botones = document.querySelectorAll('.tipo-usuario button');
    botones.forEach(function(btn) {
        btn.classList.remove('activo');
    });

    // Agregar clase 'activo' al botón clickeado
    boton.classList.add('activo');
}
</script>

</body>
</html>