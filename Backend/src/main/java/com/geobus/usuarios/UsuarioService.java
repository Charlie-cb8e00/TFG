package com.geobus.usuarios;

import java.util.Locale;

import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

@Service
public class UsuarioService {

    private final UsuarioRepository usuarioRepository;
    private final PasswordEncoder passwordEncoder;

    public UsuarioService(UsuarioRepository usuarioRepository, PasswordEncoder passwordEncoder) {
        this.usuarioRepository = usuarioRepository;
        this.passwordEncoder = passwordEncoder;
    }

    @Transactional
    public AuthDtos.UsuarioResponse registrar(AuthDtos.RegistroRequest solicitud) {
        String correo = normalizarCorreo(solicitud.correo());
        if (usuarioRepository.existsByCorreoIgnoreCase(correo)) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Ya existe una cuenta con ese correo.");
        }

        Usuario usuario = new Usuario(
                solicitud.nombre().trim(),
                correo,
                passwordEncoder.encode(solicitud.contrasena()));
        return respuesta(usuarioRepository.save(usuario));
    }

    @Transactional(readOnly = true)
    public AuthDtos.UsuarioResponse iniciarSesion(AuthDtos.LoginRequest solicitud) {
        Usuario usuario = usuarioRepository.findByCorreoIgnoreCase(normalizarCorreo(solicitud.correo()))
                .orElseThrow(() -> credencialesIncorrectas());

        if (!passwordEncoder.matches(solicitud.contrasena(), usuario.getContrasenaHash())) {
            throw credencialesIncorrectas();
        }

        return respuesta(usuario);
    }

    private static String normalizarCorreo(String correo) {
        return correo.trim().toLowerCase(Locale.ROOT);
    }

    private static ResponseStatusException credencialesIncorrectas() {
        return new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Correo o contraseña incorrectos.");
    }

    private static AuthDtos.UsuarioResponse respuesta(Usuario usuario) {
        return new AuthDtos.UsuarioResponse(usuario.getId(), usuario.getNombre(), usuario.getCorreo());
    }
}
