package com.panaderia.demo.service;

import com.panaderia.demo.model.Producto;
import com.panaderia.demo.repository.ProductoRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Optional;

@Service
@Transactional
public class ProductoService {

    @Autowired
    private ProductoRepository productoRepository;

    /**
     * Listar todos los productos disponibles (estado = DISPONIBLE)
     */
    public List<Producto> listarDisponibles() {
        return productoRepository.findByEstado(Producto.EstadoProducto.DISPONIBLE);
    }

    /**
     * Listar productos por categoría
     */
    public List<Producto> listarPorCategoria(Integer idCategoria) {
        return productoRepository.findByCategoriaIdCategoria(idCategoria);
    }

    /**
     * Buscar producto por ID
     */
    public Optional<Producto> buscarPorId(Integer id) {
        return productoRepository.findById(id);
    }

    /**
     * Listar todos los productos (incluso inactivos)
     */
    public List<Producto> listarTodos() {
        return productoRepository.findAll();
    }

    /**
     * Guardar o actualizar producto
     */
    public Producto guardar(Producto producto) {
        return productoRepository.save(producto);
    }

    /**
     * Eliminar producto
     */
    public void eliminar(Integer id) {
        productoRepository.deleteById(id);
    }

    /**
     * Buscar productos por nombre (para búsqueda)
     */
    public List<Producto> buscarPorNombre(String nombre) {
        return productoRepository.findByNombreContainingIgnoreCase(nombre);
    }
}