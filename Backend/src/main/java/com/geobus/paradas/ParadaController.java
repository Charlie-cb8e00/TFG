
package com.geobus.paradas;

import java.util.List;
import java.util.stream.Collectors;

import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/paradas")
@CrossOrigin(origins = "*")
public class ParadaController {

    private final ParadaRepository paradaRepository;
    private final ParadaLineaRepository paradaLineaRepository;

    public ParadaController(
            ParadaRepository paradaRepository,
            ParadaLineaRepository paradaLineaRepository) {
        this.paradaRepository = paradaRepository;
        this.paradaLineaRepository = paradaLineaRepository;
    }

    @GetMapping
    public List<Parada> obtenerParadas() {
        return paradaRepository.findAll();
    }

    @GetMapping("/linea/{lineaId}")
    public List<Parada> obtenerParadasPorLinea(
            @PathVariable Integer lineaId) {

        return paradaLineaRepository.findByLineaId(lineaId)
                .stream()
                .map(relacion -> paradaRepository.findById(
                        relacion.getParadaId()).orElse(null))
                .filter(parada -> parada != null)
                .collect(Collectors.toList());
    }
}
