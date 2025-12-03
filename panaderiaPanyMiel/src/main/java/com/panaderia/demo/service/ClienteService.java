package com.panaderia.demo.service;

import com.panaderia.demo.model.Cliente;
import com.panaderia.demo.repository.ClienteRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Optional;

@Service
@Transactional
public class ClienteService {

    @Autowired
    private ClienteRepository clienteRepository;


      //Registrar nuevo cliente

    public Cliente registrarCliente(Cliente cliente, String password) {
        // Validar que no exista el usuario
        if (clienteRepository.existsByUsuario(cliente.getUsuario())) {
            throw new RuntimeException("El usuario ya existe");
        }

        // Asignar la contraseña antes de guardar
        cliente.setPassword(password);

        // Guardar cliente en la base de datos
        return clienteRepository.save(cliente);
    }


     // Login de cliente

    public Optional<Cliente> login(String usuario, String password) {
        Optional<Cliente> clienteOpt = clienteRepository.findByUsuario(usuario);

        if (clienteOpt.isPresent()) {
            Cliente cliente = clienteOpt.get();

            // Verificar contraseña
            if (cliente.getPassword().equals(password)) {
                return Optional.of(cliente);
            }
        }

        return Optional.empty();
    }

}
