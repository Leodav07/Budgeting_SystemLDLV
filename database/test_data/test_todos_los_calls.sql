-- ============================================================
-- PRUEBA DE TODOS LOS CALLS (funciones y procedimientos), enumerados
-- ============================================================
-- Ejecuta el archivo COMPLETO. Cada prueba muestra primero su numero y nombre.
-- Requiere el seed cargado (test_data/seed_datos_prueba_realista.sql).
-- Todo lo que crea lleva creado_por = 'qa_test' y se borra al final.
-- Si algun CALL da error, el script se detiene ahi (es lo esperado si ese
-- procedimiento tiene un bug): corrige y vuelve a correrlo.

USE budget_system;
SET SQL_SAFE_UPDATES = 0;

-- Limpieza por si quedo algo de una corrida anterior
DELETE FROM obligaciones_transaccion WHERE creado_por = 'qa_test';
DELETE FROM transacciones WHERE creado_por = 'qa_test';
DELETE FROM presupuestos_detalles WHERE creado_por = 'qa_test';
DELETE FROM presupuestos WHERE creado_por = 'qa_test';
DELETE FROM obligaciones_fijas WHERE creado_por = 'qa_test';
DELETE FROM subcategorias WHERE id_categoria IN (SELECT id_categoria FROM categorias WHERE creado_por = 'qa_test');
DELETE FROM subcategorias WHERE creado_por = 'qa_test';
DELETE FROM categorias WHERE creado_por = 'qa_test';
DELETE FROM table_login_usuario WHERE usuario_dni = '99999999999998';
DELETE FROM usuarios WHERE usuario_dni = '99999999999998';

-- Datos base (se buscan solos en el seed)
SET @dni    = '11111111111111';
SET @qa_dni = '99999999999998';
SET @p      = (SELECT id_presupuesto FROM presupuestos WHERE usuario_dni = @dni ORDER BY id_presupuesto LIMIT 1);
SET @anio   = (SELECT MAX(anio) FROM transacciones WHERE id_presupuesto = @p);
SET @mes    = (SELECT MAX(mes) FROM transacciones WHERE id_presupuesto = @p AND anio = @anio);
SET @sc     = (SELECT id_subcategoria FROM subcategorias WHERE nombre = 'Supermercado' LIMIT 1);
SET @cat    = (SELECT id_categoria FROM subcategorias WHERE id_subcategoria = @sc);
SET @obl    = (SELECT id_obligacion FROM obligaciones_fijas WHERE usuario_dni = @dni LIMIT 1);
SET @sc_ingreso = (SELECT s.id_subcategoria FROM subcategorias s INNER JOIN categorias c ON c.id_categoria = s.id_categoria WHERE c.tipo = 'ingreso' LIMIT 1);

SELECT @dni AS usuario, @p AS presupuesto, @anio AS anio, @mes AS mes, @sc AS subcat_supermercado, @cat AS categoria, @obl AS obligacion;

-- ============================================================
-- A. FUNCIONES (10)
-- ============================================================

SELECT '1. fn_calcular_monto_ejecutado' AS prueba, fn_calcular_monto_ejecutado(@sc, @anio, @mes) AS resultado;

SELECT '2. fn_calcular_porcentaje_ejecutado' AS prueba, fn_calcular_porcentaje_ejecutado(@sc, @p, @anio, @mes) AS resultado;

SELECT '3. fn_obtener_balance_subcategoria' AS prueba, fn_obtener_balance_subcategoria(@p, @sc, @anio, @mes) AS resultado;

SELECT '4. fn_obtener_total_categoria_mes' AS prueba, fn_obtener_total_categoria_mes(@cat, @p, @anio, @mes) AS resultado;

SELECT '5. fn_obtener_total_ejecutado_categoria_mes' AS prueba, fn_obtener_total_ejecutado_categoria_mes(@cat, @anio, @mes) AS resultado;

SELECT '6. fn_dias_hasta_vencimiento' AS prueba, fn_dias_hasta_vencimiento(@obl) AS resultado;

SELECT '7. fn_validar_vigencia_presupuesto' AS prueba, fn_validar_vigencia_presupuesto(CURDATE(), @p) AS resultado;

SELECT '8. fn_obtener_categoria_por_subcategoria' AS prueba, fn_obtener_categoria_por_subcategoria(@sc) AS resultado;

SELECT '9. fn_calcular_proyeccion_gasto_mensual' AS prueba, fn_calcular_proyeccion_gasto_mensual(@sc, @anio, @mes) AS resultado;

SELECT '10. fn_obtener_promedio_gasto_subcategoria' AS prueba, fn_obtener_promedio_gasto_subcategoria(@dni, @sc, 2) AS resultado;

-- ============================================================
-- B. USUARIO y LOGIN
-- ============================================================

SELECT '11. sp_insertar_usuario' AS prueba;
CALL sp_insertar_usuario('99999999999998', 'QA', 'Test', 'Usuario', 'Prueba', 'qa_test@test.com', 10000, 'qa_test', 'hash_de_prueba');

SELECT '12. sp_actualizar_usuario' AS prueba;
CALL sp_actualizar_usuario('99999999999998', 'QA2', NULL, 'Usuario', NULL, 'qa_test@test.com', 12000, 'qa_test');

SELECT '13. sp_consultar_usuario' AS prueba;
CALL sp_consultar_usuario('99999999999998');

SELECT '14. sp_listar_usuarios' AS prueba;
CALL sp_listar_usuarios();

SELECT '15. sp_auth' AS prueba;
CALL sp_auth('11111111111111', 'x', @token);

-- ============================================================
-- C. CATEGORIA (el trigger crea la subcategoria General)
-- ============================================================

SELECT '16. sp_insertar_categoria' AS prueba;
CALL sp_insertar_categoria('QA Categoria', 'Categoria de prueba', 'gasto', 'icono', '#112233', 99, 'qa_test');

SET @qa_cat = (SELECT MAX(id_categoria) FROM categorias WHERE creado_por = 'qa_test');

SELECT '17. Trigger: subcategoria General creada automaticamente' AS prueba;
SELECT id_subcategoria, nombre, por_defecto FROM subcategorias WHERE id_categoria = @qa_cat;

SELECT '18. sp_actualizar_categoria' AS prueba;
CALL sp_actualizar_categoria(@qa_cat, 'QA Categoria v2', 'Descripcion nueva', 'qa_test');

SELECT '19. sp_consultar_categoria' AS prueba;
CALL sp_consultar_categoria(@qa_cat);

SELECT '20. sp_listar_categorias (todas)' AS prueba;
CALL sp_listar_categorias(NULL);

SELECT '21. sp_listar_categorias (solo gasto)' AS prueba;
CALL sp_listar_categorias('gasto');

-- ============================================================
-- D. SUBCATEGORIA
-- ============================================================

SELECT '22. sp_insertar_subcategoria' AS prueba;
CALL sp_insertar_subcategoria(@qa_cat, 'QA Sub', 'Subcategoria de prueba', 'qa_test');

SET @qa_sub = (SELECT MAX(id_subcategoria) FROM subcategorias WHERE creado_por = 'qa_test');

SELECT '23. sp_actualizar_subcategoria' AS prueba;
CALL sp_actualizar_subcategoria(@qa_sub, 'QA Sub v2', 'Descripcion nueva', 1, 'qa_test');

SELECT '24. sp_consultar_subcategoria' AS prueba;
CALL sp_consultar_subcategoria(@qa_sub);

SELECT '25. sp_listar_subcategorias_por_categoria' AS prueba;
CALL sp_listar_subcategorias_por_categoria(@qa_cat);

-- ============================================================
-- E. PRESUPUESTO (usuario QA, 2035-01 a 2035-06)
-- ============================================================

SELECT '26. sp_insertar_presupuesto' AS prueba;
CALL sp_insertar_presupuesto(@qa_dni, 'QA presupuesto', 'Prueba', 2035, 1, 2035, 6, 10000, 5000, 1000, 'qa_test');

SET @qa_pres = (SELECT MAX(id_presupuesto) FROM presupuestos WHERE usuario_dni = @qa_dni);

SELECT '27. sp_actualizar_presupuesto' AS prueba;
CALL sp_actualizar_presupuesto(@qa_dni, @qa_pres, 'QA presupuesto v2', 'Prueba v2', 2035, 1, 2035, 6, 10000, 5000, 1000, 'activo', 'qa_test');

SELECT '28. sp_consultar_presupuesto' AS prueba;
CALL sp_consultar_presupuesto(@qa_pres);

SELECT '29. sp_listar_presupuestos_usuario' AS prueba;
CALL sp_listar_presupuestos_usuario(@qa_dni, NULL);

-- ============================================================
-- F. DETALLE DE PRESUPUESTO
-- ============================================================

SELECT '30. sp_insertar_presupuesto_detalle' AS prueba;
CALL sp_insertar_presupuesto_detalle(@qa_pres, @qa_sub, 2000, 'Justificacion', 'qa_test');

SET @qa_det = (SELECT MAX(id_pdetalle) FROM presupuestos_detalles WHERE creado_por = 'qa_test');

SELECT '31. sp_actualizar_presupuesto_detalle' AS prueba;
CALL sp_actualizar_presupuesto_detalle(@qa_det, 2500, 'Nueva justificacion', 'qa_test');

SELECT '32. sp_consultar_presupuesto_detalle' AS prueba;
CALL sp_consultar_presupuesto_detalle(@qa_det);

SELECT '33. sp_listar_detalles_presupuesto' AS prueba;
CALL sp_listar_detalles_presupuesto(@qa_pres);

-- ============================================================
-- G. OBLIGACION FIJA
-- ============================================================

SELECT '34. sp_insertar_obligacion' AS prueba;
CALL sp_insertar_obligacion(@qa_dni, @qa_sub, 'QA obligacion', 'Prueba', 500, 10, '2035-01-01', NULL, 'qa_test');

SET @qa_obl = (SELECT MAX(id_obligacion) FROM obligaciones_fijas WHERE creado_por = 'qa_test');

SELECT '35. sp_actualizar_obligacion' AS prueba;
CALL sp_actualizar_obligacion(@qa_obl, @qa_sub, 'QA obligacion v2', 'Prueba v2', 600, 11, '2035-01-01', NULL, 'qa_test');

SELECT '36. sp_consultar_obligacion' AS prueba;
CALL sp_consultar_obligacion(@qa_obl);

SELECT '37. sp_listar_obligaciones_usuario' AS prueba;
CALL sp_listar_obligaciones_usuario(@qa_dni, 1);

-- ============================================================
-- H. TRANSACCION
-- ============================================================

SELECT '38. sp_insertar_transaccion' AS prueba;
CALL sp_insertar_transaccion(@qa_dni, @qa_pres, 2035, 1, @qa_sub, 'gasto', 'QA gasto', 300, '2035-01-15 10:00:00', 'efectivo', NULL, NULL, 'qa_test');

SET @qa_tx = (SELECT MAX(id_transaccion) FROM transacciones WHERE creado_por = 'qa_test');

SELECT '39. sp_actualizar_transaccion' AS prueba;
CALL sp_actualizar_transaccion(@qa_tx, @qa_pres, 2035, 1, @qa_sub, 'gasto', 'QA gasto v2', 350, '2035-01-16 10:00:00', 'tarjeta_debito', 'F-1', 'obs', 'qa_test');

SELECT '40. sp_consultar_transaccion' AS prueba;
CALL sp_consultar_transaccion(@qa_tx);

SELECT '41. sp_listar_transacciones_presupuesto' AS prueba;
CALL sp_listar_transacciones_presupuesto(@qa_pres);

-- ============================================================
-- I. LOGICA DE NEGOCIO (8)
-- ============================================================

SELECT '42. sp_registrar_transaccion_completa (normal)' AS prueba;
CALL sp_registrar_transaccion_completa(@qa_dni, @qa_pres, 2035, 2, @qa_sub, 'gasto', 'QA completa', 200, '2035-02-10', 'efectivo', NULL, NULL, 'qa_test', NULL);

SELECT '43. sp_registrar_transaccion_completa (pago de una obligacion)' AS prueba;
CALL sp_registrar_transaccion_completa(@qa_dni, @qa_pres, 2035, 1, @qa_sub, 'gasto', 'QA pago obligacion', 600, '2035-01-10', 'transferencia', NULL, NULL, 'qa_test', @qa_obl);

SET @json = CONCAT('[{"id_subcategoria":', @qa_sub, ',"monto_mensual":100}]');

SELECT '44. sp_crear_presupuesto_completo' AS prueba;
CALL sp_crear_presupuesto_completo(@qa_dni, 'QA completo', 'Prueba', '2036-01-01', '2036-03-31', @json, 'qa_test');

SELECT '45. sp_procesar_obligaciones_mes' AS prueba;
CALL sp_procesar_obligaciones_mes(@dni, @anio, @mes, @p);

SELECT '46. sp_calcular_balance_mensual' AS prueba;
CALL sp_calcular_balance_mensual(@dni, @p, @anio, @mes, @ingresos, @gastos, @ahorros, @balance);

SELECT '47.   -> valores OUT del balance' AS prueba;
SELECT @ingresos AS ingresos, @gastos AS gastos, @ahorros AS ahorros, @balance AS balance;

SELECT '48. sp_calcular_monto_ejecutado_mes' AS prueba;
CALL sp_calcular_monto_ejecutado_mes(@sc, @p, @anio, @mes, @monto_ejecutado);

SELECT '49.   -> valor OUT del monto ejecutado' AS prueba;
SELECT @monto_ejecutado AS monto_ejecutado;

SELECT '50. sp_calcular_porcentaje_ejecucion_mes' AS prueba;
CALL sp_calcular_porcentaje_ejecucion_mes(@sc, @p, @anio, @mes, @porcentaje);

SELECT '51.   -> valor OUT del porcentaje' AS prueba;
SELECT @porcentaje AS porcentaje;

SELECT '52. sp_obtener_resumen_categoria_mes' AS prueba;
CALL sp_obtener_resumen_categoria_mes(@cat, @p, @anio, @mes, @presupuestado, @ejecutado, @pct);

SELECT '53.   -> valores OUT del resumen' AS prueba;
SELECT @presupuestado AS presupuestado, @ejecutado AS ejecutado, @pct AS porcentaje;

SELECT '54. sp_insertar_presupuesto (QA ya terminado, 2020-01 a 2020-02, para poder cerrarlo)' AS prueba;
CALL sp_insertar_presupuesto(@qa_dni, 'QA pasado', 'x', 2020, 1, 2020, 2, 1, 1, 1, 'qa_test');

SET @qa_pres_pasado = (SELECT MAX(id_presupuesto) FROM presupuestos WHERE usuario_dni = @qa_dni AND nombre = 'QA pasado');

SELECT '55. sp_cerrar_presupuesto' AS prueba;
CALL sp_cerrar_presupuesto(@qa_pres_pasado, 'qa_test');

-- ============================================================
-- J. REPORTES (4)
-- ============================================================

SELECT '56. sp_reporte1 (ingresos vs gastos)' AS prueba;
CALL sp_reporte1(@dni, @anio, 1, @anio, @mes);

SELECT '57. sp_reporte2 (distribucion de gastos)' AS prueba;
CALL sp_reporte2(@dni, @anio, @mes);

SELECT '58. sp_reporte3 (cumplimiento del presupuesto)' AS prueba;
CALL sp_reporte3(@dni, @anio, @mes, 'gasto', @p);

SELECT '59. sp_reporte4 (estado de obligaciones)' AS prueba;
CALL sp_reporte4(@dni, @anio, @mes);

-- ============================================================
-- K. ELIMINAR (al final)
-- ============================================================

SELECT '60. sp_eliminar_transaccion' AS prueba;
CALL sp_eliminar_transaccion(@qa_tx);

SELECT '61. sp_eliminar_presupuesto_detalle' AS prueba;
CALL sp_eliminar_presupuesto_detalle(@qa_det);

SELECT '62. sp_eliminar_obligacion (baja logica)' AS prueba;
CALL sp_eliminar_obligacion(@qa_obl, 'qa_test');

SELECT '63. sp_eliminar_presupuesto (el QA terminado, sin transacciones)' AS prueba;
CALL sp_eliminar_presupuesto(@qa_pres_pasado);

SELECT '64. sp_insertar_subcategoria (una sin uso para poder eliminarla)' AS prueba;
CALL sp_insertar_subcategoria(@qa_cat, 'QA Sub sin uso', 'x', 'qa_test');

SET @qa_sub2 = (SELECT MAX(id_subcategoria) FROM subcategorias WHERE creado_por = 'qa_test');

SELECT '65. sp_eliminar_subcategoria' AS prueba;
CALL sp_eliminar_subcategoria(@qa_sub2);

SELECT '66. sp_insertar_categoria (una nueva para poder eliminarla)' AS prueba;
CALL sp_insertar_categoria('QA Categoria sola', 'x', 'gasto', NULL, NULL, 98, 'qa_test');

SET @qa_cat2 = (SELECT MAX(id_categoria) FROM categorias WHERE creado_por = 'qa_test');

SELECT '67. sp_eliminar_categoria' AS prueba;
CALL sp_eliminar_categoria(@qa_cat2);

SELECT '68. sp_eliminar_usuario (baja logica)' AS prueba;
CALL sp_eliminar_usuario('99999999999998', 'qa_test');

-- ============================================================
-- LIMPIEZA FINAL (borra todo lo que creo esta prueba)
-- ============================================================
DELETE FROM obligaciones_transaccion WHERE creado_por = 'qa_test';
DELETE FROM transacciones WHERE creado_por = 'qa_test';
DELETE FROM presupuestos_detalles WHERE creado_por = 'qa_test';
DELETE FROM presupuestos WHERE creado_por = 'qa_test';
DELETE FROM obligaciones_fijas WHERE creado_por = 'qa_test';
DELETE FROM subcategorias WHERE id_categoria IN (SELECT id_categoria FROM categorias WHERE creado_por = 'qa_test');
DELETE FROM subcategorias WHERE creado_por = 'qa_test';
DELETE FROM categorias WHERE creado_por = 'qa_test';
DELETE FROM table_login_usuario WHERE usuario_dni = '99999999999998';
DELETE FROM usuarios WHERE usuario_dni = '99999999999998';

SELECT 'FIN: se ejecutaron 68 pruebas y se limpiaron los datos de prueba.' AS resultado;

-- ============================================================
-- ERRORES ESPERADOS (opcional)
-- Cada linea debe fallar con el error que indica el comentario.
-- Ejecutalas UNA por una (Ctrl+Enter): si corres el archivo completo se detiene en la primera.
-- ============================================================
-- USUARIO_NO_EXISTE:
-- CALL sp_consultar_usuario('00000000009999');
-- CALL sp_actualizar_usuario('00000000009999', 'X', NULL, 'X', NULL, 'x@x.com', 1, 'qa');
-- CALL sp_eliminar_usuario('00000000009999', 'qa');
-- CALL sp_auth('00000000009999', 'x', @t);
-- CALL sp_reporte1('00000000009999', 2026, 1, 2026, 12);
-- CALL sp_reporte2('00000000009999', 2026, 8);
-- CALL sp_reporte3('00000000009999', 2026, 8, 'gasto', 1);
-- CALL sp_reporte4('00000000009999', 2026, 8);
-- USUARIO_YA_EXISTE:
-- CALL sp_insertar_usuario('11111111111111', 'X', NULL, 'X', NULL, 'otro@x.com', 1, 'qa', 'hash');
-- CATEGORIA_NO_EXISTE:
-- CALL sp_consultar_categoria(99999999);
-- CALL sp_actualizar_categoria(99999999, 'X', 'X', 'qa');
-- CALL sp_eliminar_categoria(99999999);
-- CALL sp_insertar_subcategoria(99999999, 'X', 'X', 'qa');
-- CALL sp_listar_subcategorias_por_categoria(99999999);
-- SUBCATEGORIA_NO_EXISTE:
-- CALL sp_consultar_subcategoria(99999999);
-- CALL sp_actualizar_subcategoria(99999999, 'X', 'X', 1, 'qa');
-- CALL sp_eliminar_subcategoria(99999999);
-- PRESUPUESTO_NO_EXISTE:
-- CALL sp_consultar_presupuesto(99999999);
-- CALL sp_actualizar_presupuesto('11111111111111', 99999999, 'x', 'x', 2035, 1, 2035, 6, 1, 1, 1, 'activo', 'qa');
-- CALL sp_eliminar_presupuesto(99999999);
-- CALL sp_cerrar_presupuesto(99999999, 'qa');
-- CALL sp_listar_detalles_presupuesto(99999999);
-- CALL sp_listar_transacciones_presupuesto(99999999);
-- PRESUPUESTO_DETALLE_NO_EXISTE:
-- CALL sp_consultar_presupuesto_detalle(99999999);
-- CALL sp_actualizar_presupuesto_detalle(99999999, 1, 'x', 'qa');
-- CALL sp_eliminar_presupuesto_detalle(99999999);
-- OBLIGACION_NO_EXISTE:
-- CALL sp_consultar_obligacion(99999999);
-- CALL sp_actualizar_obligacion(99999999, 1, 'x', 'x', 1, 1, '2035-01-01', NULL, 'qa');
-- CALL sp_eliminar_obligacion(99999999, 'qa');
-- TRANSACCION_NO_EXISTE:
-- CALL sp_consultar_transaccion(99999999);
-- CALL sp_actualizar_transaccion(99999999, 1, 2026, 8, 1, 'gasto', 'x', 1, '2026-08-10 10:00:00', 'efectivo', NULL, NULL, 'qa');
-- CALL sp_eliminar_transaccion(99999999);
-- SUBCATEGORIA_NO_GASTO (obligacion sobre una subcategoria de ingreso):
-- CALL sp_insertar_obligacion('11111111111111', @sc_ingreso, 'x', 'x', 1, 1, '2035-01-01', NULL, 'qa');
-- FECHA_FINAL_MAYOR:
-- CALL sp_insertar_obligacion('11111111111111', 1, 'x', 'x', 1, 1, '2035-05-01', '2035-01-01', 'qa');
-- TRASLAPACION y MES_FINAL_MENOR (Carlos ya tiene un presupuesto activo):
-- CALL sp_insertar_presupuesto('11111111111111', 'x', 'x', 2026, 7, 2026, 12, 1, 1, 1, 'qa');
-- CALL sp_insertar_presupuesto('11111111111111', 'x', 'x', 2040, 6, 2040, 2, 1, 1, 1, 'qa');
-- TRANSACCION_FUERA_DE_VIGENCIA, TIPO_TRANSACCION_INVALIDO, USUARIO_NO_EXISTE, SUBCATEGORIA_NO_EXISTE:
-- CALL sp_registrar_transaccion_completa('11111111111111', 1, 2040, 1, 1, 'gasto', 'x', 1, '2040-01-10', 'efectivo', NULL, NULL, 'qa', NULL);
-- CALL sp_registrar_transaccion_completa('11111111111111', 1, 2026, 8, @sc, 'ingreso', 'x', 1, '2026-08-10', 'efectivo', NULL, NULL, 'qa', NULL);
-- CALL sp_registrar_transaccion_completa('00000000009999', 1, 2026, 8, @sc, 'gasto', 'x', 1, '2026-08-10', 'efectivo', NULL, NULL, 'qa', NULL);
-- CALL sp_registrar_transaccion_completa('11111111111111', 1, 2026, 8, 99999999, 'gasto', 'x', 1, '2026-08-10', 'efectivo', NULL, NULL, 'qa', NULL);
-- PRESUPUESTO_SIN_DETALLES, PERIODO_INVALIDO, USUARIO_NO_EXISTE:
-- CALL sp_crear_presupuesto_completo('11111111111111', 'x', 'x', '2038-01-01', '2038-03-31', '[]', 'qa');
-- CALL sp_crear_presupuesto_completo('11111111111111', 'x', 'x', '2038-03-01', '2038-01-31', '[{"id_subcategoria":1,"monto_mensual":1}]', 'qa');
-- CALL sp_crear_presupuesto_completo('00000000009999', 'x', 'x', '2038-01-01', '2038-03-31', '[{"id_subcategoria":1,"monto_mensual":1}]', 'qa');
