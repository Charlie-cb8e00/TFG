package com.geobus.auth;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import java.util.Optional;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;

import com.geobus.usuarios.Usuario;
import com.geobus.usuarios.UsuarioRepository;

@ExtendWith(MockitoExtension.class)
class AuthServiceTest {

    @Mock
    private UsuarioRepository usuarioRepository;

    private PasswordEncoder passwordEncoder;
    private AuthService authService;

    @BeforeEach
    void setUp() {
        passwordEncoder = new BCryptPasswordEncoder();
        authService = new AuthService(usuarioRepository, passwordEncoder);
    }

    @Test
    void registraCorreoNormalizadoYContrasenaHasheada() {
        when(usuarioRepository.findByCorreoIgnoreCase("ana@example.com")).thenReturn(Optional.empty());
        when(usuarioRepository.save(any(Usuario.class))).thenAnswer(invocation -> invocation.getArgument(0));

        Usuario usuario = authService.registrar(
                new RegistroRequest(" Ana ", " Ana@Example.com ", "contrasena-segura"))
                .orElseThrow();

        assertEquals("Ana", usuario.getNombre());
        assertEquals("ana@example.com", usuario.getCorreo());
        assertTrue(passwordEncoder.matches("contrasena-segura", usuario.getContrasenaHash()));
        assertFalse(usuario.getContrasenaHash().contains("contrasena-segura"));
    }

    @Test
    void iniciaSesionConHashBcryptYCorreoSinDistinguirMayusculas() {
        Usuario usuario = new Usuario("Ana", "ana@example.com", passwordEncoder.encode("contrasena-segura"));
        when(usuarioRepository.findByCorreoIgnoreCase("ana@example.com")).thenReturn(Optional.of(usuario));

        assertTrue(authService.iniciarSesion(
                new InicioSesionRequest(" Ana@Example.com ", "contrasena-segura")).isPresent());
        assertFalse(authService.iniciarSesion(
                new InicioSesionRequest("ana@example.com", "otra-contrasena")).isPresent());
    }

    @Test
    void rechazaRegistroDuplicadoYContrasenasQueBcryptTruncaria() {
        Usuario existente = new Usuario("Ana", "ana@example.com", "hash");
        when(usuarioRepository.findByCorreoIgnoreCase("ana@example.com")).thenReturn(Optional.of(existente));

        assertTrue(authService.registrar(
                new RegistroRequest("Ana", "ana@example.com", "contrasena-segura")).isEmpty());
        assertThrows(IllegalArgumentException.class, () -> authService.registrar(
                new RegistroRequest("Ana", "nueva@example.com", "á".repeat(37))));
        verify(usuarioRepository, never()).save(any(Usuario.class));
    }
}
