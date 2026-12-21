package com.geobus.avisos;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import java.util.Optional;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import com.geobus.paradas.ParadaRepository;

@ExtendWith(MockitoExtension.class)
class AvisoServiceTest {

    @Mock
    private AvisoRepository avisoRepository;

    @Mock
    private ParadaRepository paradaRepository;

    @InjectMocks
    private AvisoService avisoService;

    @Test
    void noActualizaAvisoDeOtroUsuario() {
        when(avisoRepository.findByIdAndUsuarioId(12L, 7L)).thenReturn(Optional.empty());

        assertFalse(avisoService.actualizar(
                7L,
                12L,
                new AvisoRequest("Casa", java.time.LocalTime.of(7, 30), 5L)).isPresent());
        verify(avisoRepository).findByIdAndUsuarioId(12L, 7L);
        verify(paradaRepository, never()).existsById(5L);
    }

    @Test
    void noEliminaAvisoDeOtroUsuario() {
        when(avisoRepository.findByIdAndUsuarioId(12L, 7L)).thenReturn(Optional.empty());

        assertFalse(avisoService.eliminar(7L, 12L));
        verify(avisoRepository, never()).delete(org.mockito.ArgumentMatchers.any(Aviso.class));
    }
}
