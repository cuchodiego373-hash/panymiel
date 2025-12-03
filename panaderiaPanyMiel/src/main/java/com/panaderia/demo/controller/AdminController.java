package com.panaderia.demo.controller;

import com.panaderia.demo.model.Administrador;
import com.panaderia.demo.model.Pedido;
import com.panaderia.demo.model.Producto;
import com.panaderia.demo.model.CategoriaProducto;
import com.panaderia.demo.service.*;
import jakarta.servlet.http.HttpSession;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;
import org.springframework.web.multipart.MultipartFile;

import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.io.File;
import java.util.HashMap;
import java.util.Map;  // ← ESTE ES EL QUE FALTA
import java.math.BigDecimal;

@Controller
@RequestMapping("/admin")
public class AdminController {

    @Autowired
    private ProductoService productoService;

    @Autowired
    private CategoriaService categoriaService;

    @Autowired
    private PedidoService pedidoService;

    @Autowired
    private VentaService ventaService;

    @Autowired
    private MetricasService metricasService;

    // ============================================
    // DASHBOARD PRINCIPAL
    // ============================================
    @GetMapping("/dashboard")
    public String dashboard(HttpSession session, Model model, RedirectAttributes redirect) {
        // Verificar que sea admin
        if (session.getAttribute("adminLogueado") == null) {
            redirect.addFlashAttribute("error", "Debes iniciar sesión como administrador");
            return "redirect:/login";
        }

        Administrador admin = (Administrador) session.getAttribute("adminLogueado");
        model.addAttribute("admin", admin);

        // Estadísticas
        model.addAttribute("totalProductos", productoService.listarTodos().size());
        model.addAttribute("totalPedidos", pedidoService.listarTodos().size());
        model.addAttribute("pedidosPendientes", pedidoService.listarPorEstado(Pedido.EstadoPedido.PENDIENTE).size());
        model.addAttribute("totalVentas", ventaService.listarTodas().size());

        return "admin/dashboard";
    }

    // ============================================
    // GESTIÓN DE PRODUCTOS
    // ============================================
    @GetMapping("/productos")
    public String gestionProductos(HttpSession session, Model model, RedirectAttributes redirect) {
        if (session.getAttribute("adminLogueado") == null) {
            redirect.addFlashAttribute("error", "Acceso denegado");
            return "redirect:/login";
        }

        model.addAttribute("productos", productoService.listarTodos());
        model.addAttribute("categorias", categoriaService.listarActivas());
        return "admin/modificar";
    }

    // Crear producto
    @PostMapping("/productos/crear")
    public String crearProducto(@RequestParam String nombre,
                                @RequestParam Integer idCategoria,
                                @RequestParam BigDecimal precio,
                                @RequestParam Integer stock,
                                @RequestParam(required = false) String descripcion,
                                @RequestParam String imagenUrl,
                                @RequestParam Producto.EstadoProducto estado,
                                RedirectAttributes redirect) {
        try {
            Producto producto = new Producto();
            producto.setNombre(nombre);
            producto.setPrecio(precio);
            producto.setStock(stock);
            producto.setDescripcion(descripcion);
            producto.setImagenUrl(imagenUrl);
            producto.setEstado(estado);

            CategoriaProducto categoria = categoriaService.buscarPorId(idCategoria).orElse(null);
            producto.setCategoria(categoria);

            productoService.guardar(producto);

            System.out.println("✅ Producto creado: " + nombre + " | Precio: S/ " + precio + " | Stock: " + stock);

            redirect.addFlashAttribute("mensaje", "✅ Producto creado exitosamente");
            return "redirect:/admin/productos";

        } catch (Exception e) {
            System.err.println("❌ Error al crear producto: " + e.getMessage());
            redirect.addFlashAttribute("error", "Error al crear producto: " + e.getMessage());
            return "redirect:/admin/productos";
        }
    }

    // Obtener producto por ID (para AJAX)
    @GetMapping("/productos/{id}")
    @ResponseBody
    public ResponseEntity<Producto> obtenerProducto(@PathVariable Integer id) {
        return productoService.buscarPorId(id)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }
    // Agregar estos métodos en AdminController.java después del método obtenerProducto

    // Mostrar página de edición
    @GetMapping("/productos/editar/{id}")
    public String mostrarFormularioEditar(@PathVariable Integer id, Model model, RedirectAttributes redirect) {
        try {
            Producto producto = productoService.buscarPorId(id)
                    .orElseThrow(() -> new RuntimeException("Producto no encontrado"));

            model.addAttribute("producto", producto);
            model.addAttribute("categorias", categoriaService.listarActivas());

            return "admin/editar-producto";
        } catch (Exception e) {
            redirect.addFlashAttribute("error", "Producto no encontrado");
            return "redirect:/admin/productos";
        }
    }

    // Actualizar producto
    @PostMapping("/productos/actualizar/{id}")
    public String actualizarProducto(@PathVariable Integer id,
                                     @RequestParam String nombre,
                                     @RequestParam Integer idCategoria,
                                     @RequestParam BigDecimal precio,
                                     @RequestParam Integer stock,
                                     @RequestParam(required = false) String descripcion,
                                     @RequestParam(required = false) String imagenUrl,
                                     @RequestParam Producto.EstadoProducto estado,
                                     RedirectAttributes redirect) {
        try {
            Producto producto = productoService.buscarPorId(id)
                    .orElseThrow(() -> new RuntimeException("Producto no encontrado"));

            producto.setNombre(nombre);
            producto.setPrecio(precio);
            producto.setStock(stock);
            producto.setDescripcion(descripcion);
            producto.setEstado(estado);

            if (imagenUrl != null && !imagenUrl.trim().isEmpty()) {
                producto.setImagenUrl(imagenUrl);
            }

            CategoriaProducto categoria = categoriaService.buscarPorId(idCategoria).orElse(null);
            producto.setCategoria(categoria);

            productoService.guardar(producto);

            System.out.println("✏️ Producto actualizado: " + nombre + " | ID: " + id);

            redirect.addFlashAttribute("mensaje", "✅ Producto actualizado exitosamente");
            return "redirect:/admin/productos";

        } catch (Exception e) {
            System.err.println("❌ Error al actualizar producto: " + e.getMessage());
            redirect.addFlashAttribute("error", "Error al actualizar producto: " + e.getMessage());
            return "redirect:/admin/productos";
        }
    }

    // Modificar producto
    @PostMapping("/productos/modificar")
    public String modificarProducto(@RequestParam Integer idProducto,
                                    @RequestParam String nombre,
                                    @RequestParam Integer idCategoria,
                                    @RequestParam BigDecimal precio,
                                    @RequestParam Integer stock,
                                    @RequestParam(required = false) String descripcion,
                                    @RequestParam(required = false) String imagenUrl,
                                    @RequestParam Producto.EstadoProducto estado,
                                    RedirectAttributes redirect) {
        try {
            Producto producto = productoService.buscarPorId(idProducto)
                    .orElseThrow(() -> new RuntimeException("Producto no encontrado"));

            producto.setNombre(nombre);
            producto.setPrecio(precio);
            producto.setStock(stock);
            producto.setDescripcion(descripcion);
            producto.setEstado(estado);

            // Solo actualizar imagen si se proporciona una nueva
            if (imagenUrl != null && !imagenUrl.trim().isEmpty()) {
                producto.setImagenUrl(imagenUrl);
            }

            CategoriaProducto categoria = categoriaService.buscarPorId(idCategoria).orElse(null);
            producto.setCategoria(categoria);

            productoService.guardar(producto);

            System.out.println("✏️ Producto modificado: " + nombre + " | ID: " + idProducto);

            redirect.addFlashAttribute("mensaje", "✅ Producto modificado exitosamente");
            return "redirect:/admin/productos";

        } catch (Exception e) {
            System.err.println("❌ Error al modificar producto: " + e.getMessage());
            redirect.addFlashAttribute("error", "Error al modificar producto: " + e.getMessage());
            return "redirect:/admin/productos";
        }
    }

    // Eliminar producto
    @DeleteMapping("/productos/eliminar/{id}")
    @ResponseBody
    public ResponseEntity<Void> eliminarProducto(@PathVariable Integer id) {
        try {
            productoService.eliminar(id);
            System.out.println("🗑️ Producto eliminado - ID: " + id);
            return ResponseEntity.ok().build();
        } catch (Exception e) {
            System.err.println("❌ Error al eliminar producto: " + e.getMessage());
            return ResponseEntity.badRequest().build();
        }
    }

    // ============================================
    // GESTIÓN DE PEDIDOS
    // ============================================
    @GetMapping("/pedidos")
    public String gestionPedidos(HttpSession session, Model model, RedirectAttributes redirect) {
        if (session.getAttribute("adminLogueado") == null) {
            redirect.addFlashAttribute("error", "Acceso denegado");
            return "redirect:/login";
        }

        model.addAttribute("pedidos", pedidoService.listarTodos());
        return "admin/gestion";
    }

    // Cambiar estado de pedido
    @PostMapping("/pedidos/cambiar-estado/{id}")
    @ResponseBody
    public ResponseEntity<Void> cambiarEstadoPedido(@PathVariable Integer id,
                                                    @RequestBody EstadoRequest request) {
        try {
            Pedido.EstadoPedido nuevoEstado = Pedido.EstadoPedido.valueOf(request.getEstado());
            pedidoService.cambiarEstado(id, nuevoEstado);
            return ResponseEntity.ok().build();
        } catch (Exception e) {
            System.err.println("❌ Error al cambiar estado: " + e.getMessage());
            return ResponseEntity.badRequest().build();
        }
    }

    // Cancelar pedido
    @PostMapping("/pedidos/cancelar/{id}")
    @ResponseBody
    public ResponseEntity<Void> cancelarPedido(@PathVariable Integer id) {
        try {
            pedidoService.cancelarPedido(id);
            return ResponseEntity.ok().build();
        } catch (Exception e) {
            System.err.println("❌ Error al cancelar pedido: " + e.getMessage());
            return ResponseEntity.badRequest().build();
        }
    }

    // ============================================
    // MÉTRICAS
    // ============================================
    @GetMapping("/metricas")
    public String metricas(HttpSession session, Model model, RedirectAttributes redirect) {
        if (session.getAttribute("adminLogueado") == null) {
            redirect.addFlashAttribute("error", "Acceso denegado");
            return "redirect:/login";
        }

        System.out.println("📊 Generando métricas...");

        // Métricas principales
        model.addAttribute("ventasTotales", metricasService.obtenerVentasTotales());
        model.addAttribute("pedidosTotales", metricasService.obtenerTotalPedidos());
        model.addAttribute("productosMasVendidos", metricasService.obtenerProductosVendidos());
        model.addAttribute("promedioVenta", metricasService.obtenerPromedioVenta());

        // Datos para gráficos
        model.addAttribute("ventasUltimos7Dias", metricasService.obtenerVentasUltimos7Dias());
        model.addAttribute("topProductos", metricasService.obtenerTopProductos());
        model.addAttribute("ventasPorCategoria", metricasService.obtenerVentasPorCategoria());

        System.out.println("✅ Métricas generadas correctamente");

        return "admin/metricas";
    }

    // Clase auxiliar para recibir JSON
    static class EstadoRequest {
        private String estado;
        public String getEstado() { return estado; }
        public void setEstado(String estado) { this.estado = estado; }
    }

// SUBIR IMAGEN

    @PostMapping("/productos/upload-imagen")
    @ResponseBody
    public ResponseEntity<Map<String, String>> subirImagen(@RequestParam("file") MultipartFile file) {
        Map<String, String> response = new HashMap<>();

        try {
            if (file.isEmpty()) {
                response.put("error", "Archivo vacío");
                return ResponseEntity.badRequest().body(response);
            }

            String nombreOriginal = file.getOriginalFilename();
            String extension = nombreOriginal.substring(nombreOriginal.lastIndexOf("."));
            String nombreUnico = System.currentTimeMillis() + extension;

            String uploadDir = "src/main/resources/static/img/productos/";
            File dir = new File(uploadDir);
            if (!dir.exists()) dir.mkdirs();

            Path destino = Paths.get(uploadDir + nombreUnico);
            Files.copy(file.getInputStream(), destino, StandardCopyOption.REPLACE_EXISTING);

            String imageUrl = "/img/productos/" + nombreUnico;
            response.put("url", imageUrl);

            System.out.println("✅ Imagen guardada: " + imageUrl);
            return ResponseEntity.ok(response);

        } catch (Exception e) {
            response.put("error", e.getMessage());
            return ResponseEntity.status(500).body(response);
        }
    }
    // Obtener detalle completo del pedido (para modal)
    @GetMapping("/pedidos/detalle/{id}")
    @ResponseBody
    public ResponseEntity<Pedido> obtenerDetallePedido(@PathVariable Integer id) {
        try {
            Pedido pedido = pedidoService.buscarPorId(id)
                    .orElseThrow(() -> new RuntimeException("Pedido no encontrado"));

            System.out.println("📋 Obteniendo detalle del pedido #" + id);

            return ResponseEntity.ok(pedido);
        } catch (Exception e) {
            System.err.println("❌ Error al obtener detalle: " + e.getMessage());
            return ResponseEntity.notFound().build();
        }
    }
}