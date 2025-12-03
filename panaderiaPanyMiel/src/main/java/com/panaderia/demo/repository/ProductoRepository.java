package com.panaderia.demo.repository;

import com.panaderia.demo.model.Producto;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface ProductoRepository extends JpaRepository<Producto, Integer> {

    // Buscar productos por estado
    List<Producto> findByEstado(Producto.EstadoProducto estado);

    // Buscar productos por categoría
    List<Producto> findByCategoriaIdCategoria(Integer idCategoria);

    // Buscar productos por nombre (búsqueda)
    List<Producto> findByNombreContainingIgnoreCase(String nombre);
}