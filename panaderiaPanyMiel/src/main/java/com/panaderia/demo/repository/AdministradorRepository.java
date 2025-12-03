package com.panaderia.demo.repository;

import com.panaderia.demo.model.Administrador;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public interface AdministradorRepository extends JpaRepository<Administrador, Integer> {

    // Buscar admin por usuario
    Optional<Administrador> findByUsuario(String usuario);

}