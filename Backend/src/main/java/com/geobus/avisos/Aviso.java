package com.geobus.avisos;

import java.time.LocalTime;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import jakarta.persistence.UniqueConstraint;
import jakarta.validation.constraints.NotBlank;

@Entity
@Table(
        name = "aviso",
        uniqueConstraints = @UniqueConstraint(
                name = "uq_aviso_usuario_parada_hora",
                columnNames = {"usuario_id", "parada_id", "hora"}))
public class Aviso {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id")
    private Long id;

    @NotBlank
    @Column(name = "nombre", nullable = false)
    private String nombre;

    @Column(name = "hora", nullable = false)
    private LocalTime hora;

    @Column(name = "usuario_id", nullable = false)
    private Long usuarioId;

    @Column(name = "parada_id", nullable = false)
    private Long paradaId;

    protected Aviso() {
    }

    public Aviso(String nombre, LocalTime hora, Long usuarioId, Long paradaId) {
        this.nombre = nombre;
        this.hora = hora;
        this.usuarioId = usuarioId;
        this.paradaId = paradaId;
    }

    public Long getId() {
        return id;
    }

    public String getNombre() {
        return nombre;
    }

    public LocalTime getHora() {
        return hora;
    }

    public Long getUsuarioId() {
        return usuarioId;
    }

    public Long getParadaId() {
        return paradaId;
    }

    public void actualizar(String nombre, LocalTime hora, Long paradaId) {
        this.nombre = nombre;
        this.hora = hora;
        this.paradaId = paradaId;
    }
}
