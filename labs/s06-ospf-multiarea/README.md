# Sesión 6 — OSPF multiárea y diagnóstico

**Objetivo:** entender el papel de los ABR y diagnosticar fallas de OSPF con método.

```
                 ÁREA 0
 h1 ── r1 ─────────────── r2 ──(área 1)── r4 ── h4
         \               /
          \             /
             r3 ──(área 2)── r5 ── h5
```

| Enlace / red | Área | Direcciones |
| --- | --- | --- |
| r1–r2 | 0 | 10.0.12.0/30 (r1 .1, r2 .2) |
| r1–r3 | 0 | 10.0.13.0/30 (r1 .1, r3 .2) |
| r2–r3 | 0 | 10.0.23.0/30 (r2 .1, r3 .2) |
| r2–r4 | 1 | 10.1.24.0/30 (r2 .1, r4 .2) |
| r3–r5 | 2 | 10.2.35.0/30 (r3 .1, r5 .2) |
| LAN h1 / h4 / h5 | 0 / 1 / 2 | 192.168.1.0/24 · 192.168.4.0/24 · 192.168.5.0/24 |
| Router-ID esperado | — | r1 1.1.1.1 · r2 2.2.2.2 · r3 3.3.3.3 · r4 4.4.4.4 · r5 5.5.5.5 |

```bash
cd labs/s06-ospf-multiarea
sudo containerlab deploy
```

## El reto

La red **ya está configurada**, pero no funciona: hay **cuatro fallas**. Tu trabajo es encontrarlas y corregirlas hasta que todos los hosts hagan ping entre sí.

Reglas:
- No borres toda la configuración para empezar de cero.
- Por cada falla anota: síntoma, comando que la reveló y corrección aplicada.

## Método sugerido (de abajo hacia arriba)

1. **Capa 1–3:** ¿las interfaces están arriba y con la IP correcta? `show interface brief`, `ping` al vecino directo.
2. **Vecindades:** `show ip ospf neighbor`. Si un vecino no aparece o no llega a `Full`, compara en ambos lados: área, Hello/Dead, máscara, tipo de red, router-id, interfaces pasivas.
   - `show ip ospf interface ethX`
   - `show running-config`
3. **Base de datos:** `show ip ospf database`. ¿Están los LSA tipo 3 (summary) que generan los ABR?
4. **Rutas:** `show ip route ospf` y `show ip ospf route` (esta última marca con `IA` las rutas inter-área).
   Si cambias un router-id, aplica el cambio con `clear ip ospf process`.
5. **Logs:** FRR escribe sus mensajes en la salida del contenedor. Revisa `docker logs clab-s06-r3 2>&1 | tail -30` y busca avisos de router-id duplicado o de intervalos que no coinciden.

También puedes capturar: `../../scripts/capturar.sh clab-s06-r4 eth1 "ip proto 89"`.

## Cuando todo funcione

1. Identifica los ABR y explica qué LSA generan hacia cada área.
2. En r2, resume el área 1 hacia el área 0:

   ```
   router ospf
    area 1 range 192.168.4.0/23
   ```

   Revisa el cambio en `show ip route` de r1.
3. En r1, origina una ruta por defecto hacia toda la red con `default-information originate always` y comprueba que aparece en r4 y r5.

## Tarea

Informe de diagnóstico con las cuatro fallas (síntoma, evidencia, corrección) y la salida final de `show ip ospf neighbor` en cada router.
