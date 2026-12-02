package com.geobus.usuarios;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import java.util.Optional;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.server.ResponseStatusException;

@ExtendWith(MockitoExtension.class)
class UsuarioServiceTest {

    @Mock
    private UsuarioRepository usuarioRepository;

    @Mock
    private PasswordEncoder passwordEncoder;

    @InjectMocks
    private UsuarioService usuarioService;

    @Test
    void registrarGuardaCorreoNormalizadoYContrasenaCodificada() {
        when(usuarioRepository.existsByCorreoIgnoreCase("carlos@example.com")).thenReturn(false);
        when(passwordEncoder.encode("GeoBus123!")).thenReturn("$2a$hash");
        when(usuarioRepository.save(any(Usuario.class))).thenAnswer(invocacion -> invocacion.getArgument(0));

        usuarioService.registrar(new AuthDtos.RegistroRequest(
                " Carlos ", " Carlos@Example.com ", "GeoBus123!"));

        ArgumentCaptor<Usuario> usuarioCaptor = ArgumentCaptor.forClass(Usuario.class);
        verify(usuarioRepository).save(usuarioCaptor.capture());
        Usuario guardado = usuarioCaptor.getValue();
        assertEquals("Carlos", guardado.getNombre());
        assertEquals("carlos@example.com", guardado.getCorreo());
        assertEquals("$2a$hash", guardado.getContrasenaHash());
    }

    @Test
    void registrarRechazaCorreoExistente() {
        when(usuarioRepository.existsByCorreoIgnoreCase("carlos@example.com")).thenReturn(true);

        ResponseStatusException error = assertThrows(
                ResponseStatusException.class,
                () -> usuarioService.registrar(new AuthDtos.RegistroRequest(
                        "Carlos", "carlos@example.com", "GeoBus123!")));

        assertEquals(HttpStatus.CONFLICT, error.getStatusCode());
    }

    @Test
    void iniciarSesionAceptaContrasenaCorrecta() {
        Usuario usuario = new Usuario("Carlos", "carlos@example.com", "$2a$hash");
        when(usuarioRepository.findByCorreoIgnoreCase("carlos@example.com")).thenReturn(Optional.of(usuario));
        when(passwordEncoder.matches("GeoBus123!", "$2a$hash")).thenReturn(true);

        AuthDtos.UsuarioResponse respuesta = usuarioService.iniciarSesion(
                new AuthDtos.LoginRequest("carlos@example.com", "GeoBus123!"));

        assertEquals("Carlos", respuesta.nombre());
        assertEquals("carlos@example.com", respuesta.correo());
    }

    @Test
    void iniciarSesionRechazaContrasenaIncorrecta() {
        Usuario usuario = new Usuario("Carlos", "carlos@example.com", "$2a$hash");
        when(usuarioRepository.findByCorreoIgnoreCase("carlos@example.com")).thenReturn(Optional.of(usuario));
        when(passwordEncoder.matches("incorrecta", "$2a$hash")).thenReturn(false);

        ResponseStatusException error = assertThrows(
                ResponseStatusException.class,
                () -> usuarioService.iniciarSesion(
                        new AuthDtos.LoginRequest("carlos@example.com", "incorrecta")));

        assertEquals(HttpStatus.UNAUTHORIZED, error.getStatusCode());
    }
}
