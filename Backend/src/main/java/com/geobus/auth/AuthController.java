package com.geobus.auth;

import java.util.Map;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import com.geobus.usuarios.Usuario;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;
import jakarta.validation.Valid;

@RestController
@RequestMapping("/api/auth")
@Validated
public class AuthController {

    private static final String SESSION_USER_ID = "geobus.userId";

    private final AuthService authService;

    public AuthController(AuthService authService) {
        this.authService = authService;
    }

    @PostMapping("/register")
    public ResponseEntity<?> registrar(
            @Valid @RequestBody RegistroRequest request,
            HttpServletRequest servletRequest) {
        try {
            var usuario = authService.registrar(request);
            if (usuario.isEmpty()) {
                return ResponseEntity.status(HttpStatus.CONFLICT)
                        .body(Map.of("message", "Ya existe una cuenta con ese correo."));
            }
            iniciarSesion(servletRequest, usuario.get());
            return ResponseEntity.status(HttpStatus.CREATED).body(respuesta(usuario.get()));
        } catch (IllegalArgumentException exception) {
            return ResponseEntity.badRequest().body(Map.of("message", exception.getMessage()));
        }
    }

    @PostMapping("/login")
    public ResponseEntity<?> iniciarSesion(
            @Valid @RequestBody InicioSesionRequest request,
            HttpServletRequest servletRequest) {
        var usuario = authService.iniciarSesion(request);
        if (usuario.isEmpty()) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                    .body(Map.of("message", "Correo o contraseña incorrectos."));
        }
        iniciarSesion(servletRequest, usuario.get());
        return ResponseEntity.ok(respuesta(usuario.get()));
    }

    @GetMapping("/me")
    public ResponseEntity<?> usuarioActual(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session == null || !(session.getAttribute(SESSION_USER_ID) instanceof Long userId)) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED).body(Map.of("message", "No hay una sesión activa."));
        }

        var usuario = authService.buscarPorId(userId);
        if (usuario.isEmpty()) {
            session.invalidate();
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                    .body(Map.of("message", "No hay una sesión activa."));
        }
        return ResponseEntity.ok(respuesta(usuario.get()));
    }

    @PostMapping("/logout")
    public ResponseEntity<Void> cerrarSesion(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session != null) {
            session.invalidate();
        }
        return ResponseEntity.noContent().build();
    }

    private void iniciarSesion(HttpServletRequest request, Usuario usuario) {
        HttpSession session = request.getSession(false);
        if (session == null) {
            session = request.getSession(true);
        } else {
            request.changeSessionId();
        }
        session.setAttribute(SESSION_USER_ID, usuario.getId());
    }

    private UsuarioRespuesta respuesta(Usuario usuario) {
        return new UsuarioRespuesta(usuario.getId(), usuario.getNombre(), usuario.getCorreo());
    }
}
