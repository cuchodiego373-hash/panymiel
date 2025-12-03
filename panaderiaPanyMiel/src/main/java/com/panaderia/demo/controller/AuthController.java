package com.panaderia.demo.controller;

import com.panaderia.demo.model.Administrador;
import com.panaderia.demo.model.Cliente;
import com.panaderia.demo.service.AdministradorService;
import com.panaderia.demo.service.ClienteService;
import jakarta.servlet.http.HttpSession;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.util.Optional;

@Controller
@RequestMapping("/auth")
public class AuthController {

    @Autowired
    private ClienteService clienteService;

    @Autowired
    private AdministradorService administradorService;

    // Procesar LOGIN (Cliente o Admin)
    @PostMapping("/login")
    public String login(@RequestParam String usuario,
                        @RequestParam String password,
                        @RequestParam String rol,
                        HttpSession session,
                        RedirectAttributes redirect) {

        System.out.println("🔐 Intento de login - Usuario: " + usuario + " | Rol: " + rol);

        if ("admin".equals(rol)) {
            // Login como ADMINISTRADOR
            Optional<Administrador> adminOpt = administradorService.login(usuario, password);

            if (adminOpt.isPresent()) {
                Administrador admin = adminOpt.get();

                // Guardar en sesión
                session.setAttribute("adminLogueado", admin);
                session.setAttribute("idAdmin", admin.getIdAdmin());
                session.setAttribute("nombreAdmin", admin.getNombre() + " " + admin.getApellido());
                session.setAttribute("tipoUsuario", "ADMIN");

                System.out.println("✅ Login admin exitoso - ID: " + admin.getIdAdmin());
                System.out.println("========================================");
                System.out.println("👤 Admin: " + admin.getNombre() + " " + admin.getApellido());
                System.out.println("🔑 Sesión iniciada correctamente");
                System.out.println("========================================");

                redirect.addFlashAttribute("mensaje", "¡Bienvenido Administrador " + admin.getNombre() + "!");
                return "redirect:/admin/dashboard";

            } else {
                System.out.println("❌ Login admin fallido");
                redirect.addFlashAttribute("error", "Usuario o contraseña de administrador incorrectos");
                return "redirect:/login";
            }

        } else {
            // Login como CLIENTE
            Optional<Cliente> clienteOpt = clienteService.login(usuario, password);

            if (clienteOpt.isPresent()) {
                Cliente cliente = clienteOpt.get();

                // Guardar en sesión
                session.setAttribute("clienteLogueado", cliente);
                session.setAttribute("idCliente", cliente.getIdCliente());
                session.setAttribute("nombreCliente", cliente.getNombres() + " " + cliente.getApellidos());
                session.setAttribute("tipoUsuario", "CLIENTE");

                System.out.println("✅ Login cliente exitoso - ID: " + cliente.getIdCliente());

                redirect.addFlashAttribute("mensaje", "¡Bienvenido " + cliente.getNombres() + "!");
                return "redirect:/producto";

            } else {
                System.out.println("❌ Login cliente fallido");
                redirect.addFlashAttribute("error", "Usuario o contraseña incorrectos");
                return "redirect:/login";
            }
        }
    }

    // Procesar REGISTRO (clientes)
    @PostMapping("/register")
    public String register(@RequestParam String nombres,
                           @RequestParam String apellidos,
                           @RequestParam String usuario,
                           @RequestParam(required = false) String email,
                           @RequestParam(required = false) String direccion,
                           @RequestParam String password,
                           RedirectAttributes redirect) {

        System.out.println("📝 Intento de registro - Usuario: " + usuario);

        try {
            // Crear cliente
            Cliente cliente = new Cliente();
            cliente.setNombres(nombres);
            cliente.setApellidos(apellidos);
            cliente.setUsuario(usuario);
            cliente.setEmail(email);
            cliente.setDireccion(direccion);

            // Registrar
            clienteService.registrarCliente(cliente, password);

            System.out.println("✅ Cliente registrado: " + usuario);

            redirect.addFlashAttribute("mensaje", "¡Registro exitoso! Ahora puedes iniciar sesión");
            return "redirect:/login?form=login";

        } catch (RuntimeException e) {
            System.err.println("❌ Error al registrar: " + e.getMessage());
            redirect.addFlashAttribute("error", e.getMessage());
            return "redirect:/login?form=register";
        }
    }

    // Cerrar sesión
    @GetMapping("/logout")
    public String logout(HttpSession session, RedirectAttributes redirect) {
        String tipoUsuario = (String) session.getAttribute("tipoUsuario");
        System.out.println("👋 Cerrando sesión - Tipo: " + tipoUsuario);
        session.invalidate();
        redirect.addFlashAttribute("mensaje", "Has cerrado sesión correctamente");
        return "redirect:/login";
    }
}