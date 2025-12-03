package com.panaderia.demo.controller;

import com.panaderia.demo.model.Producto;
import com.panaderia.demo.model.CategoriaProducto;
import com.panaderia.demo.service.ProductoService;
import com.panaderia.demo.service.CategoriaService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;

import java.util.List;

@Controller
public class ProductoController {

    @Autowired
    private ProductoService productoService;

    @Autowired
    private CategoriaService categoriaService;

    @GetMapping("/producto")
    public String mostrarProductos(
            @RequestParam(required = false) Integer categoria,
            @RequestParam(required = false) String buscar,
            Model model) {

        List<Producto> productos;
        List<CategoriaProducto> categorias = categoriaService.listarActivas();

        // Filtrar por categoría o búsqueda
        if (categoria != null && categoria > 0) {
            productos = productoService.listarPorCategoria(categoria);
        } else if (buscar != null && !buscar.trim().isEmpty()) {
            productos = productoService.buscarPorNombre(buscar);
        } else {
            productos = productoService.listarDisponibles();
        }

        model.addAttribute("productos", productos);
        model.addAttribute("categorias", categorias);
        model.addAttribute("categoriaSeleccionada", categoria);
        model.addAttribute("busqueda", buscar);

        return "producto";
    }
}