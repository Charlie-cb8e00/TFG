package com.geobus.avisos;

import java.time.LocalTime;

public record AvisoResponse(Long id, String nombre, LocalTime hora, Long paradaId) {

    public static AvisoResponse from(Aviso aviso) {
        return new AvisoResponse(
                aviso.getId(),
                aviso.getNombre(),
                aviso.getHora(),
                aviso.getParadaId());
    }
}
