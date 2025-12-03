package com.panaderia.demo.repository;

import com.panaderia.demo.model.Venta;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface VentaRepository extends JpaRepository<Venta, Integer> {

    // Buscar venta por ID de pedido
    Optional<Venta> findByPedidoIdPedido(Integer idPedido);

    // Buscar ventas por estado
    List<Venta> findByEstadoOrderByFechaVentaDesc(Venta.EstadoVenta estado);

    // Listar todas ordenadas por fecha
    List<Venta> findAllByOrderByFechaVentaDesc();
}