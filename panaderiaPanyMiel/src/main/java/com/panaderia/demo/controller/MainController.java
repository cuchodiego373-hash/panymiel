package com.panaderia.demo.controller;

import com.panaderia.demo.service.ProductoService;  // ✅ IMPORTANTE
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;

@Controller
public class MainController {

    @Autowired
    private ProductoService productoService;  // ✅ Inyección correcta

    @GetMapping("/")
    public String home() {
        return "redirect:/index";
    }

    @GetMapping("/index")
    public String index() {
        return "index";
    }

    @GetMapping("/login")
    public String login(@RequestParam(name="form", required=false, defaultValue="login") String form,
                        Model model) {
        model.addAttribute("form", form);
        return "login";
    }

    @GetMapping("/catalogo")
    public String catalogo(Model model) {
        model.addAttribute("productos", productoService.listarDisponibles());
        return "catalogo";
    }

    @GetMapping("/contactanos")
    public String contactanos() {
        return "contactanos";
    }

    @GetMapping("/publicidad")
    public String publicidad() {
        return "publicidad";
    }

    @GetMapping("/servicios")
    public String servicios() {
        return "servicios";
    }
}