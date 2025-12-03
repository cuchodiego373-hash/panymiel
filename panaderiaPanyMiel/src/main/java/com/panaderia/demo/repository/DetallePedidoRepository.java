package com.panaderia.demo.repository;

import com.panaderia.demo.model.DetallePedido;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;


@Repository
public interface DetallePedidoRepository extends JpaRepository<DetallePedido, Integer> {

    // Buscar detalles por pedido
    List<DetallePedido> findByPedidoIdPedido(Integer idPedido);
}