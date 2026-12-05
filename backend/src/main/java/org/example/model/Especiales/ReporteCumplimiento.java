package org.example.model.Especiales;

import java.math.BigDecimal;
import java.sql.Date;
import java.time.LocalDateTime;

public record ReporteCumplimiento (
        String nombre_obligacion,
        BigDecimal monto_fijo,
        int vence_dia,
        int id_obligacion,
        int dias_restantes,
        LocalDateTime fecha_ultimo_pago,
        String estado
){
}
