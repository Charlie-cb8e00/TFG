package com.geobus.usuarios;

import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/auth")
@CrossOrigin(origins = "*")
public class AuthController {

    private final UsuarioService usuarioService;

    public AuthController(UsuarioService usuarioService) {
        this.usuarioService = usuarioService;
    }

    @PostMapping("/registro")
    @ResponseStatus(HttpStatus.CREATED)
    public AuthDtos.UsuarioResponse registrar(@Valid @RequestBody AuthDtos.RegistroRequest solicitud) {
        return usuarioService.registrar(solicitud);
    }

    @PostMapping("/login")
    public AuthDtos.UsuarioResponse iniciarSesion(@Valid @RequestBody AuthDtos.LoginRequest solicitud) {
        return usuarioService.iniciarSesion(solicitud);
    }
}
