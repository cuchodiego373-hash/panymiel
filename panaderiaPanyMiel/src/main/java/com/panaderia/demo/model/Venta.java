package com.panaderia.demo.model;

import jakarta.persistence.*;
import lombok.Data;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Data
@Table(name = "VENTA")
public class Venta {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id_venta")
    private Integer idVenta;

    @OneToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "id_pedido", nullable = false, unique = true)
    private Pedido pedido;

    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "id_admin")
    private Administrador admin;

    @Column(name = "fecha_venta")
    private LocalDateTime fechaVenta;

    @Column(name = "monto_pagado", nullable = false, precision = 10, scale = 2)
    private BigDecimal montoPagado;

    @Enumerated(EnumType.STRING)
    @Column(name = "metodo_pago")
    private MetodoPago metodoPago = MetodoPago.EFECTIVO;

    @Enumerated(EnumType.STRING)
    @Column(name = "tipo_comprobante")
    private TipoComprobante tipoComprobante = TipoComprobante.BOLETA;

    @Enumerated(EnumType.STRING)
    @Column(name = "estado")
    private EstadoVenta estado = EstadoVenta.PAGADO;

    @PrePersist
    protected void onCreate() {
        this.fechaVenta = LocalDateTime.now();
    }

    // Enums
    public enum MetodoPago {
        EFECTIVO,
        TARJETA,
        YAPE,
        PLIN
    }

    public enum TipoComprobante {
        BOLETA,
        FACTURA,
        NINGUNO
    }

    public enum EstadoVenta {
        PAGADO,
        PENDIENTE,
        ANULADO
    }
}