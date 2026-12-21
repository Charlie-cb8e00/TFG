package com.geobus.avisos;

import java.time.LocalTime;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.Size;

public record AvisoRequest(
        @NotBlank @Size(max = 150) String nombre,
        @NotNull LocalTime hora,
        @NotNull @Positive Long paradaId) {
}
