package com.panaderia.demo.model;
import jakarta.persistence.*;
import lombok.*;


import java.time.LocalDateTime;

@Entity
@Data
@Table(name = "CLIENTE")
public class Cliente {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id_cliente")
    private Integer idCliente;

    @Column(name = "nombres", nullable = false)
    private String nombres;

    @Column(name = "apellidos", nullable = false)
    private String apellidos;

    @Column(name = "usuario", nullable = false, unique = true)
    private String usuario;

    @Column(name = "email")
    private String email;

    @Column(name = "direccion")
    private String direccion;

    @Column(name = "password", nullable = false)
    private String password;


    @Column(name = "fecha_registro")
    private LocalDateTime fechaRegistro;


    @PrePersist
    protected void onCreate() {
        this.fechaRegistro = LocalDateTime.now();
    }


}