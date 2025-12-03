package com.panaderia.demo.service;

import com.panaderia.demo.model.Administrador;
import com.panaderia.demo.repository.AdministradorRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.util.List;
import java.util.Optional;

@Service
@Transactional
public class AdministradorService {

    @Autowired
    private AdministradorRepository administradorRepository;


     //Login de administrador

    public Optional<Administrador> login(String usuario, String contraseña) {
        Optional<Administrador> adminOpt = administradorRepository.findByUsuario(usuario);

        if (adminOpt.isPresent()) {
            Administrador admin = adminOpt.get();

            // Verificar que esté activo
            if (admin.getEstado() != Administrador.EstadoAdmin.ACTIVO) {
                return Optional.empty();
            }

            // Comparar contraseña
            if (contraseña.equals(admin.getContraseña())) {
                return Optional.of(admin);
            }
        }

        return Optional.empty();
    }


}