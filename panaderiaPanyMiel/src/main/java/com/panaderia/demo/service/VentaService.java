package com.panaderia.demo.service;

import com.panaderia.demo.model.Pedido;
import com.panaderia.demo.model.Venta;
import com.panaderia.demo.repository.VentaRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.List;
import java.util.Optional;

@Service
@Transactional
public class VentaService {

    @Autowired
    private VentaRepository ventaRepository;

    /**
     * Crear una nueva venta
     */
    public Venta crearVenta(Pedido pedido,
                            BigDecimal montoPagado,
                            Venta.MetodoPago metodoPago,
                            Venta.TipoComprobante tipoComprobante) {

        // Verificar que no exista una venta para este pedido
        Optional<Venta> ventaExistente = ventaRepository.findByPedidoIdPedido(pedido.getIdPedido());
        if (ventaExistente.isPresent()) {
            throw new RuntimeException("Ya existe una venta registrada para este pedido");
        }

        // Crear la venta
        Venta venta = new Venta();
        venta.setPedido(pedido);
        venta.setMontoPagado(montoPagado);
        venta.setMetodoPago(metodoPago);
        venta.setTipoComprobante(tipoComprobante);
        venta.setEstado(Venta.EstadoVenta.PAGADO);

        Venta ventaGuardada = ventaRepository.save(venta);

        System.out.println("💳 Venta registrada - ID: " + ventaGuardada.getIdVenta() +
                " | Monto: S/ " + String.format("%.2f", montoPagado) +
                " | Método: " + metodoPago);

        return ventaGuardada;
    }

    /**
     * Buscar venta por ID
     */
    public Optional<Venta> buscarPorId(Integer id) {
        return ventaRepository.findById(id);
    }

    /**
     * Buscar venta por pedido
     */
    public Optional<Venta> buscarPorPedido(Integer idPedido) {
        return ventaRepository.findByPedidoIdPedido(idPedido);
    }

    /**
     * Listar todas las ventas
     */
    public List<Venta> listarTodas() {
        return ventaRepository.findAllByOrderByFechaVentaDesc();
    }

    /**
     * Listar ventas por estado
     */
    public List<Venta> listarPorEstado(Venta.EstadoVenta estado) {
        return ventaRepository.findByEstadoOrderByFechaVentaDesc(estado);
    }

    /**
     * Anular venta
     */
    public Venta anularVenta(Integer idVenta) {
        Venta venta = ventaRepository.findById(idVenta)
                .orElseThrow(() -> new RuntimeException("Venta no encontrada"));

        venta.setEstado(Venta.EstadoVenta.ANULADO);
        return ventaRepository.save(venta);
    }
}