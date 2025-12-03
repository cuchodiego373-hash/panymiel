package com.panaderia.demo.repository;

import com.panaderia.demo.model.Cliente;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public interface ClienteRepository extends JpaRepository<Cliente, Integer> {

    // Buscar cliente por usuario
    Optional<Cliente> findByUsuario(String usuario);

    // Verificar si existe un usuario
    boolean existsByUsuario(String usuario);

}

