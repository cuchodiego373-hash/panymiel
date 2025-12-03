package com.panaderia.demo.service;

import com.panaderia.demo.model.DetallePedido;
import com.panaderia.demo.model.Pedido;
import com.panaderia.demo.model.Venta;
import com.panaderia.demo.repository.PedidoRepository;
import com.panaderia.demo.repository.VentaRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.*;
import java.util.stream.Collectors;

@Service
public class MetricasService {

    @Autowired
    private VentaRepository ventaRepository;

    @Autowired
    private PedidoRepository pedidoRepository;

    /**
     * Obtener ventas totales
     */
    public BigDecimal obtenerVentasTotales() {
        List<Venta> ventas = ventaRepository.findAll();
        return ventas.stream()
                .map(Venta::getMontoPagado)
                .reduce(BigDecimal.ZERO, BigDecimal::add);
    }

    /**
     * Obtener total de pedidos
     */
    public int obtenerTotalPedidos() {
        return (int) pedidoRepository.count();
    }

    /**
     * Obtener total de productos vendidos
     */
    public int obtenerProductosVendidos() {
        List<Pedido> pedidos = pedidoRepository.findAll();
        return pedidos.stream()
                .flatMap(p -> p.getDetalles().stream())
                .mapToInt(DetallePedido::getCantidad)
                .sum();
    }

    /**
     * Obtener promedio de venta
     */
    public BigDecimal obtenerPromedioVenta() {
        List<Venta> ventas = ventaRepository.findAll();
        if (ventas.isEmpty()) return BigDecimal.ZERO;

        BigDecimal total = obtenerVentasTotales();
        return total.divide(BigDecimal.valueOf(ventas.size()), 2, BigDecimal.ROUND_HALF_UP);
    }

    /**
     * Obtener ventas de los últimos 7 días
     */
    public Map<String, BigDecimal> obtenerVentasUltimos7Dias() {
        Map<String, BigDecimal> ventasPorDia = new LinkedHashMap<>();
        String[] diasSemana = {"Lun", "Mar", "Mié", "Jue", "Vie", "Sáb", "Dom"};

        LocalDate hoy = LocalDate.now();

        for (int i = 6; i >= 0; i--) {
            LocalDate fecha = hoy.minusDays(i);
            LocalDateTime inicioDelDia = fecha.atStartOfDay();
            LocalDateTime finDelDia = fecha.atTime(23, 59, 59);

            List<Venta> ventasDelDia = ventaRepository.findAll().stream()
                    .filter(v -> v.getFechaVenta().isAfter(inicioDelDia) &&
                            v.getFechaVenta().isBefore(finDelDia))
                    .collect(Collectors.toList());

            BigDecimal totalDia = ventasDelDia.stream()
                    .map(Venta::getMontoPagado)
                    .reduce(BigDecimal.ZERO, BigDecimal::add);

            int diaSemana = (fecha.getDayOfWeek().getValue() - 1) % 7;
            ventasPorDia.put(diasSemana[diaSemana], totalDia);
        }

        return ventasPorDia;
    }

    /**
     * Obtener top 5 productos más vendidos
     */
    public List<Map<String, Object>> obtenerTopProductos() {
        List<Pedido> pedidos = pedidoRepository.findAll();

        // Agrupar por producto y sumar cantidades
        Map<String, Integer> productoCantidades = new HashMap<>();
        Map<String, BigDecimal> productoTotales = new HashMap<>();

        for (Pedido pedido : pedidos) {
            for (DetallePedido detalle : pedido.getDetalles()) {
                if (detalle.getProducto() != null) {
                    String nombre = detalle.getProducto().getNombre();
                    productoCantidades.merge(nombre, detalle.getCantidad(), Integer::sum);
                    BigDecimal subtotal = detalle.getPrecioUnitario()
                            .multiply(BigDecimal.valueOf(detalle.getCantidad()));
                    productoTotales.merge(nombre, subtotal, BigDecimal::add);
                }
            }
        }

        // Crear lista y ordenar
        return productoCantidades.entrySet().stream()
                .sorted(Map.Entry.<String, Integer>comparingByValue().reversed())
                .limit(5)
                .map(entry -> {
                    Map<String, Object> item = new HashMap<>();
                    item.put("nombre", entry.getKey());
                    item.put("cantidad", entry.getValue());
                    item.put("total", productoTotales.getOrDefault(entry.getKey(), BigDecimal.ZERO));
                    return item;
                })
                .collect(Collectors.toList());
    }

    /**
     * Obtener ventas por categoría
     */
    public Map<String, BigDecimal> obtenerVentasPorCategoria() {
        List<Pedido> pedidos = pedidoRepository.findAll();
        Map<String, BigDecimal> ventasPorCategoria = new HashMap<>();

        for (Pedido pedido : pedidos) {
            for (DetallePedido detalle : pedido.getDetalles()) {
                if (detalle.getProducto() != null &&
                        detalle.getProducto().getCategoria() != null) {
                    String categoria = detalle.getProducto().getCategoria().getNombre();
                    BigDecimal subtotal = detalle.getSubtotal();
                    ventasPorCategoria.merge(categoria, subtotal, BigDecimal::add);
                }
            }
        }

        return ventasPorCategoria;
    }
}