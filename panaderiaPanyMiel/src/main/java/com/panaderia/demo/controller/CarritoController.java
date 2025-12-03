package com.panaderia.demo.controller;

import com.panaderia.demo.model.Producto;
import com.panaderia.demo.service.ProductoService;
import jakarta.servlet.http.HttpSession;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Controller
@RequestMapping("/carrito")
public class CarritoController {

    @Autowired
    private ProductoService productoService;

    // ===============================================
    // AGREGAR PRODUCTO AL CARRITO
    // ===============================================
    @PostMapping("/agregar")
    public String agregarProducto(@RequestParam Integer idProducto,
                                  @RequestParam(defaultValue = "1") Integer cantidad,
                                  HttpSession session,
                                  RedirectAttributes redirect) {

        // Verificar que haya usuario logueado
        if (session.getAttribute("clienteLogueado") == null &&
                session.getAttribute("adminLogueado") == null) {
            redirect.addFlashAttribute("error", "Debes iniciar sesión para agregar productos");
            return "redirect:/login";
        }

        // Obtener el carrito de la sesión (o crear uno nuevo)
        @SuppressWarnings("unchecked")
        Map<Integer, ItemCarrito> carrito = (Map<Integer, ItemCarrito>) session.getAttribute("carrito");

        if (carrito == null) {
            carrito = new HashMap<>();
        }

        // Buscar el producto
        Producto producto = productoService.buscarPorId(idProducto).orElse(null);

        if (producto == null) {
            redirect.addFlashAttribute("error", "Producto no encontrado");
            return "redirect:/producto";
        }

        // Verificar stock
        if (producto.getStock() < cantidad) {
            redirect.addFlashAttribute("error", "Stock insuficiente para " + producto.getNombre());
            return "redirect:/producto";
        }

        // Si el producto ya está en el carrito, aumentar cantidad
        if (carrito.containsKey(idProducto)) {
            ItemCarrito item = carrito.get(idProducto);
            int nuevaCantidad = item.getCantidad() + cantidad;

            if (nuevaCantidad > producto.getStock()) {
                redirect.addFlashAttribute("error", "No hay suficiente stock de " + producto.getNombre());
                return "redirect:/producto";
            }

            item.setCantidad(nuevaCantidad);
            item.setSubtotal(producto.getPrecio().multiply(BigDecimal.valueOf(nuevaCantidad)));
        } else {
            // Agregar nuevo producto al carrito
            ItemCarrito nuevoItem = new ItemCarrito();
            nuevoItem.setIdProducto(producto.getIdProducto());
            nuevoItem.setNombre(producto.getNombre());
            nuevoItem.setImagen(producto.getImagenUrl());
            nuevoItem.setPrecio(producto.getPrecio());
            nuevoItem.setCantidad(cantidad);
            nuevoItem.setSubtotal(producto.getPrecio().multiply(BigDecimal.valueOf(cantidad)));

            carrito.put(idProducto, nuevoItem);
        }

        // Guardar carrito en sesión
        session.setAttribute("carrito", carrito);

        redirect.addFlashAttribute("mensaje", "✅ Producto agregado al carrito");
        return "redirect:/producto";
    }

    // ===============================================
    // ELIMINAR PRODUCTO DEL CARRITO
    // ===============================================
    @PostMapping("/eliminar")
    public String eliminarProducto(@RequestParam Integer idProducto,
                                   HttpSession session,
                                   RedirectAttributes redirect) {

        @SuppressWarnings("unchecked")
        Map<Integer, ItemCarrito> carrito = (Map<Integer, ItemCarrito>) session.getAttribute("carrito");

        if (carrito != null && carrito.containsKey(idProducto)) {
            carrito.remove(idProducto);
            session.setAttribute("carrito", carrito);
            redirect.addFlashAttribute("mensaje", "Producto eliminado del carrito");
        }

        return "redirect:/producto";
    }

    // ===============================================
    // VACIAR TODO EL CARRITO
    // ===============================================
    @PostMapping("/vaciar")
    public String vaciarCarrito(HttpSession session, RedirectAttributes redirect) {
        session.removeAttribute("carrito");
        redirect.addFlashAttribute("mensaje", "Carrito vaciado");
        return "redirect:/producto";
    }

    // ===============================================
    // VER RESUMEN DE COMPRA
    // ===============================================
    @GetMapping("/resumen")
    public String verResumen(HttpSession session, Model model, RedirectAttributes redirect) {

        // Verificar sesión
        if (session.getAttribute("clienteLogueado") == null &&
                session.getAttribute("adminLogueado") == null) {
            redirect.addFlashAttribute("error", "Debes iniciar sesión");
            return "redirect:/login";
        }

        @SuppressWarnings("unchecked")
        Map<Integer, ItemCarrito> carrito = (Map<Integer, ItemCarrito>) session.getAttribute("carrito");

        if (carrito == null || carrito.isEmpty()) {
            redirect.addFlashAttribute("error", "Tu carrito está vacío");
            return "redirect:/producto";
        }

        // Calcular totales (sin IGV)
        BigDecimal total = BigDecimal.ZERO;
        for (ItemCarrito item : carrito.values()) {
            total = total.add(item.getSubtotal());
        }

        model.addAttribute("carrito", new ArrayList<>(carrito.values()));
        model.addAttribute("subtotal", total);
        model.addAttribute("total", total);

        return "resumen-compra";
    }

    // ===============================================
    // CLASE INTERNA: ITEM DEL CARRITO
    // ===============================================
    public static class ItemCarrito {
        private Integer idProducto;
        private String nombre;
        private String imagen;
        private BigDecimal precio;
        private Integer cantidad;
        private BigDecimal subtotal;

        // Getters y Setters
        public Integer getIdProducto() { return idProducto; }
        public void setIdProducto(Integer idProducto) { this.idProducto = idProducto; }

        public String getNombre() { return nombre; }
        public void setNombre(String nombre) { this.nombre = nombre; }

        public String getImagen() { return imagen; }
        public void setImagen(String imagen) { this.imagen = imagen; }

        public BigDecimal getPrecio() { return precio; }
        public void setPrecio(BigDecimal precio) { this.precio = precio; }

        public Integer getCantidad() { return cantidad; }
        public void setCantidad(Integer cantidad) { this.cantidad = cantidad; }

        public BigDecimal getSubtotal() { return subtotal; }
        public void setSubtotal(BigDecimal subtotal) { this.subtotal = subtotal; }
    }
}