package com.panaderia.demo.controller;

import com.panaderia.demo.controller.CarritoController.ItemCarrito;
import com.panaderia.demo.model.Cliente;
import com.panaderia.demo.model.Pedido;
import com.panaderia.demo.model.Venta;
import com.panaderia.demo.service.PedidoService;
import com.panaderia.demo.service.VentaService;
import jakarta.servlet.http.HttpSession;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.math.BigDecimal;
import java.util.Map;

@Controller
@RequestMapping("/pedido")
public class PedidoController {

    @Autowired
    private PedidoService pedidoService;

    @Autowired
    private VentaService ventaService;

    /**
     * Confirmar y crear el pedido + venta
     */
    @PostMapping("/confirmar")
    public String confirmarPedido(@RequestParam String tipoEntrega,
                                  @RequestParam(required = false) String direccionEntrega,
                                  @RequestParam(required = false) String observaciones,
                                  @RequestParam String metodoPago,
                                  @RequestParam String tipoComprobante,
                                  HttpSession session,
                                  RedirectAttributes redirect) {

        try {
            // Verificar sesión
            Cliente cliente = (Cliente) session.getAttribute("clienteLogueado");
            if (cliente == null) {
                redirect.addFlashAttribute("error", "Debes iniciar sesión");
                return "redirect:/login";
            }

            // Obtener carrito
            @SuppressWarnings("unchecked")
            Map<Integer, ItemCarrito> carrito = (Map<Integer, ItemCarrito>) session.getAttribute("carrito");

            if (carrito == null || carrito.isEmpty()) {
                redirect.addFlashAttribute("error", "Tu carrito está vacío");
                return "redirect:/producto";
            }

            // Validar dirección si es delivery
            Pedido.TipoEntrega tipo = Pedido.TipoEntrega.valueOf(tipoEntrega);
            if (tipo == Pedido.TipoEntrega.DELIVERY &&
                    (direccionEntrega == null || direccionEntrega.trim().isEmpty())) {
                redirect.addFlashAttribute("error", "Debes especificar una dirección para delivery");
                return "redirect:/carrito/resumen";
            }

            // Crear el pedido
            Pedido pedido = pedidoService.crearPedido(
                    cliente,
                    carrito,
                    tipo,
                    direccionEntrega,
                    observaciones
            );

            // Convertir metodoPago y tipoComprobante a enums
            Venta.MetodoPago metodo = Venta.MetodoPago.valueOf(metodoPago);
            Venta.TipoComprobante comprobante = Venta.TipoComprobante.valueOf(tipoComprobante);

            // Crear la venta
            Venta venta = ventaService.crearVenta(
                    pedido,
                    pedido.getTotal(),
                    metodo,
                    comprobante
            );

            // LOGS EN CONSOLA
            System.out.println("========================================");
            System.out.println("✅ PEDIDO REGISTRADO CON ÉXITO");
            System.out.println("========================================");
            System.out.println("📦 ID Pedido: " + pedido.getIdPedido());
            System.out.println("👤 Cliente: " + cliente.getNombres() + " " + cliente.getApellidos());
            System.out.println("💰 Total: S/ " + String.format("%.2f", pedido.getTotal()));
            System.out.println("🚚 Tipo Entrega: " + pedido.getTipoEntrega());
            System.out.println("📍 Dirección: " + (pedido.getDireccionEntrega() != null ? pedido.getDireccionEntrega() : "Recojo en tienda"));
            System.out.println("💳 Método Pago: " + venta.getMetodoPago());
            System.out.println("🧾 Comprobante: " + venta.getTipoComprobante());
            System.out.println("🆔 ID Venta: " + venta.getIdVenta());
            System.out.println("========================================");

            // Limpiar carrito
            session.removeAttribute("carrito");

            // Mensaje de éxito
            redirect.addFlashAttribute("mensaje",
                    "🎉 ¡Pedido realizado con éxito! " +
                            "Tu pedido #" + pedido.getIdPedido() + " ha sido registrado. " +
                            "Total: S/ " + String.format("%.2f", pedido.getTotal()));

            // Redirigir a productos
            return "redirect:/producto";

        } catch (RuntimeException e) {
            System.err.println("❌ Error al procesar pedido: " + e.getMessage());
            e.printStackTrace();
            redirect.addFlashAttribute("error", "Error al procesar el pedido: " + e.getMessage());
            return "redirect:/carrito/resumen";
        }
    }

    /**
     * Ver mis pedidos (cliente)
     */
    @GetMapping("/mis-pedidos")
    public String misPedidos(HttpSession session, Model model, RedirectAttributes redirect) {

        Cliente cliente = (Cliente) session.getAttribute("clienteLogueado");
        if (cliente == null) {
            redirect.addFlashAttribute("error", "Debes iniciar sesión");
            return "redirect:/login";
        }

        model.addAttribute("pedidos", pedidoService.listarPorCliente(cliente.getIdCliente()));
        return "mis-pedidos";
    }
}