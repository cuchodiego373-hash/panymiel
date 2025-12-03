package com.panaderia.demo.repository;

import com.panaderia.demo.model.Pedido;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface PedidoRepository extends JpaRepository<Pedido, Integer> {

    // Buscar pedidos por estado
    List<Pedido> findByEstadoOrderByFechaPedidoDesc(Pedido.EstadoPedido estado);

    // Buscar todos ordenados por fecha
    List<Pedido> findAllByOrderByFechaPedidoDesc();

    // Buscar pedidos de un cliente
    List<Pedido> findByClienteIdClienteOrderByFechaPedidoDesc(Integer idCliente);
}