package com.panaderia.demo.service;

import com.panaderia.demo.controller.CarritoController.ItemCarrito;
import com.panaderia.demo.model.*;
import com.panaderia.demo.repository.DetallePedidoRepository;
import com.panaderia.demo.repository.PedidoRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;
import java.util.Optional;

@Service
@Transactional
public class PedidoService {

    @Autowired
    private PedidoRepository pedidoRepository;

    @Autowired
    private DetallePedidoRepository detallePedidoRepository;

    @Autowired
    private ProductoService productoService;

    /**
     * Crear un nuevo pedido desde el carrito
     */
    public Pedido crearPedido(Cliente cliente,
                              Map<Integer, ItemCarrito> carrito,
                              Pedido.TipoEntrega tipoEntrega,
                              String direccionEntrega,
                              String observaciones) {

        if (carrito == null || carrito.isEmpty()) {
            throw new RuntimeException("El carrito está vacío");
        }

        System.out.println("📦 Creando nuevo pedido para cliente: " + cliente.getUsuario());

        // Crear el pedido
        Pedido pedido = new Pedido();
        pedido.setCliente(cliente);
        pedido.setTipoEntrega(tipoEntrega);
        pedido.setDireccionEntrega(direccionEntrega);
        pedido.setObservaciones(observaciones);
        pedido.setEstado(Pedido.EstadoPedido.PENDIENTE);

        // Agregar detalles del pedido
        int itemCount = 0;
        for (Map.Entry<Integer, ItemCarrito> entry : carrito.entrySet()) {
            ItemCarrito item = entry.getValue();

            // Buscar el producto
            Producto producto = productoService.buscarPorId(item.getIdProducto())
                    .orElseThrow(() -> new RuntimeException("Producto no encontrado: " + item.getNombre()));

            // Verificar stock
            if (producto.getStock() < item.getCantidad()) {
                throw new RuntimeException("Stock insuficiente para: " + producto.getNombre());
            }

            // Crear detalle
            DetallePedido detalle = new DetallePedido();
            detalle.setProducto(producto);
            detalle.setCantidad(item.getCantidad());
            detalle.setPrecioUnitario(item.getPrecio());
            detalle.calcularSubtotal();

            pedido.agregarDetalle(detalle);

            // Reducir stock
            int stockAnterior = producto.getStock();
            producto.setStock(producto.getStock() - item.getCantidad());
            if (producto.getStock() == 0) {
                producto.setEstado(Producto.EstadoProducto.AGOTADO);
            }
            productoService.guardar(producto);

            itemCount++;
            System.out.println("   ✓ Producto: " + producto.getNombre() +
                    " | Cantidad: " + item.getCantidad() +
                    " | Stock: " + stockAnterior + " → " + producto.getStock());
        }

        // Calcular totales
        pedido.calcularTotales();

        // Guardar pedido
        Pedido pedidoGuardado = pedidoRepository.save(pedido);

        System.out.println("✅ Pedido creado exitosamente - ID: " + pedidoGuardado.getIdPedido() +
                " | Items: " + itemCount +
                " | Total: S/ " + String.format("%.2f", pedidoGuardado.getTotal()));

        return pedidoGuardado;
    }

    /**
     * Listar todos los pedidos
     */
    public List<Pedido> listarTodos() {
        return pedidoRepository.findAllByOrderByFechaPedidoDesc();
    }

    /**
     * Listar pedidos por estado
     */
    public List<Pedido> listarPorEstado(Pedido.EstadoPedido estado) {
        return pedidoRepository.findByEstadoOrderByFechaPedidoDesc(estado);
    }

    /**
     * Buscar pedido por ID
     */
    public Optional<Pedido> buscarPorId(Integer id) {
        return pedidoRepository.findById(id);
    }

    /**
     * Cambiar estado del pedido
     */
    public Pedido cambiarEstado(Integer idPedido, Pedido.EstadoPedido nuevoEstado) {
        Pedido pedido = pedidoRepository.findById(idPedido)
                .orElseThrow(() -> new RuntimeException("Pedido no encontrado"));

        System.out.println("🔄 Cambio de estado - Pedido #" + idPedido +
                ": " + pedido.getEstado() + " → " + nuevoEstado);

        pedido.setEstado(nuevoEstado);
        return pedidoRepository.save(pedido);
    }

    /**
     * Cancelar pedido (devuelve stock)
     */
    public Pedido cancelarPedido(Integer idPedido) {
        Pedido pedido = pedidoRepository.findById(idPedido)
                .orElseThrow(() -> new RuntimeException("Pedido no encontrado"));

        // Solo se puede cancelar si está pendiente o confirmado
        if (pedido.getEstado() != Pedido.EstadoPedido.PENDIENTE &&
                pedido.getEstado() != Pedido.EstadoPedido.CONFIRMADO) {
            throw new RuntimeException("No se puede cancelar un pedido en estado: " + pedido.getEstado());
        }

        System.out.println("❌ Cancelando pedido #" + idPedido);

        // Devolver stock
        for (DetallePedido detalle : pedido.getDetalles()) {
            Producto producto = detalle.getProducto();
            if (producto != null) {
                int stockAnterior = producto.getStock();
                producto.setStock(producto.getStock() + detalle.getCantidad());
                if (producto.getStock() > 0) {
                    producto.setEstado(Producto.EstadoProducto.DISPONIBLE);
                }
                productoService.guardar(producto);

                System.out.println("   ↩️  Stock devuelto - " + producto.getNombre() +
                        ": " + stockAnterior + " → " + producto.getStock());
            }
        }

        pedido.setEstado(Pedido.EstadoPedido.CANCELADO);
        return pedidoRepository.save(pedido);
    }

    /**
     * Listar pedidos de un cliente
     */
    public List<Pedido> listarPorCliente(Integer idCliente) {
        return pedidoRepository.findByClienteIdClienteOrderByFechaPedidoDesc(idCliente);
    }
}