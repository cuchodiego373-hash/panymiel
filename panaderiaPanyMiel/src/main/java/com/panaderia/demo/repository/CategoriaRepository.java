package com.panaderia.demo.repository;

import com.panaderia.demo.model.CategoriaProducto;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface CategoriaRepository extends JpaRepository<CategoriaProducto, Integer> {

    // Buscar categorías por estado
    List<CategoriaProducto> findByEstado(CategoriaProducto.EstadoCategoria estado);

    // Buscar categoría por nombre
    CategoriaProducto findByNombre(String nombre);
}