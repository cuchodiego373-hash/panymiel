package com.panaderia.demo.service;

import com.panaderia.demo.model.CategoriaProducto;
import com.panaderia.demo.repository.CategoriaRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Optional;

@Service
@Transactional
public class CategoriaService {

    @Autowired
    private CategoriaRepository categoriaRepository;

    /**
     * Listar todas las categorías activas
     */
    public List<CategoriaProducto> listarActivas() {
        return categoriaRepository.findByEstado(CategoriaProducto.EstadoCategoria.ACTIVO);
    }

    /**
     * Listar todas las categorías
     */
    public List<CategoriaProducto> listarTodas() {
        return categoriaRepository.findAll();
    }

    /**
     * Buscar categoría por ID
     */
    public Optional<CategoriaProducto> buscarPorId(Integer id) {
        return categoriaRepository.findById(id);
    }

    /**
     * Guardar o actualizar categoría
     */
    public CategoriaProducto guardar(CategoriaProducto categoria) {
        return categoriaRepository.save(categoria);
    }

    /**
     * Eliminar categoría
     */
    public void eliminar(Integer id) {
        categoriaRepository.deleteById(id);
    }
}