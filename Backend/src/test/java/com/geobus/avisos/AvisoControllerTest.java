package com.geobus.avisos;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;

import java.time.LocalTime;
import java.util.Optional;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.http.HttpStatus;
import org.springframework.mock.web.MockHttpServletRequest;

@ExtendWith(MockitoExtension.class)
class AvisoControllerTest {

    @Mock
    private AvisoService avisoService;

    @Test
    void crearUsaElUsuarioDeLaSesion() {
        AvisoController controller = new AvisoController(avisoService);
        MockHttpServletRequest request = new MockHttpServletRequest();
        request.getSession().setAttribute("geobus.userId", 42L);
        AvisoRequest body = new AvisoRequest("Casa", LocalTime.of(7, 30), 5L);
        AvisoResponse created = new AvisoResponse(8L, "Casa", LocalTime.of(7, 30), 5L);
        when(avisoService.crear(42L, body)).thenReturn(Optional.of(created));

        var response = controller.crear(body, request);

        assertEquals(HttpStatus.CREATED, response.getStatusCode());
        verify(avisoService).crear(42L, body);
    }

    @Test
    void rechazaCrearSinSesion() {
        AvisoController controller = new AvisoController(avisoService);

        var response = controller.crear(
                new AvisoRequest("Casa", LocalTime.of(7, 30), 5L),
                new MockHttpServletRequest());

        assertEquals(HttpStatus.UNAUTHORIZED, response.getStatusCode());
        verifyNoInteractions(avisoService);
    }
}
