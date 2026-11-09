# Diagnóstico inicial de nivel

**Fecha:** 8 de noviembre de 2026
**Método:** cuestionario de 16 preguntas en 4 rondas (fundamentos, switching y Cisco, sistemas, servicios y seguridad), más el perfil declarado.

## Resultados por pregunta

| # | Tema | Tu respuesta | Resultado | Respuesta correcta y explicación |
|---|---|---|---|---|
| 1 | Subnetting /26 | No lo sé | ❌ | Un /26 forma bloques de 64 direcciones (0–63, 64–127…). La .50 cae en 0–63, así que la **red es .0 y el broadcast es .63** |
| 2 | IP 169.254.x.x | No obtuvo respuesta DHCP | ✅ | Es APIPA: el equipo se asigna una IP porque ningún servidor DHCP le respondió |
| 3 | Ping a 8.8.8.8 funciona, pero la web no abre | Resolución DNS | ✅ | Hay conectividad IP, pero falla la traducción de nombres a IP |
| 4 | Capa de un switch | Capa 3, dirección IP | ❌ | Un switch tradicional es **capa 2 y reenvía por dirección MAC** (con su tabla MAC). Quien decide por IP es el router |
| 5 | Para qué sirve una VLAN | Segmentar dominios de broadcast | ✅ | |
| 6 | Comunicación entre VLANs | Un dispositivo de capa 3 | ✅ | |
| 7 | CLI de Cisco | No la he usado | ⚪ | El comando era `show ip interface brief` |
| 8 | STP | No lo sé | ❌ | STP evita **bucles de capa 2** (tormentas de broadcast) cuando hay enlaces redundantes entre switches |
| 9 | IP en Linux | No uso Linux | ⚪ | El comando es `ip a` |
| 10 | Sysprep | Generalizar la imagen | ✅ | |
| 11 | Ansible | Es agentless | ✅ | |
| 12 | Scripting | Ejecuto scripts de otros | ⚪ | Nivel inicial |
| 13 | Conocimiento de la red real | Sé dónde está el rack y qué equipos hay; tengo acceso administrativo | ⚠️ | No conoces aún los rangos IP, el DHCP ni las VLANs (ver riesgos) |
| 14 | NAT/PAT | No lo sé | ❌ | Traduce las IP privadas a la IP pública, para que muchos equipos salgan a Internet con una sola dirección |
| 15 | VPN frente a abrir un puerto | La VPN crea un túnel cifrado y autenticado | ✅ | |
| 16 | Virtualización y servidores | Nunca | ⚪ | Sin experiencia |

**Leyenda:** ✅ correcta · ❌ incorrecta o desconocida · ⚪ sin experiencia práctica · ⚠️ riesgo

## Nivel por área

| Área | Nivel | Justificación |
|---|---|---|
| Diagnóstico de fallas a nivel usuario (DHCP, DNS) | **Intermedio inicial** | Identificas bien los síntomas típicos de soporte |
| Conceptos de segmentación (VLAN, inter-VLAN) | **Básico sólido** | Entiendes para qué existen, aunque nunca los has configurado |
| Fundamentos teóricos (OSI, subnetting, NAT) | **Básico con vacíos** | Confundes las capas 2 y 3, no sabes calcular subredes y no conoces NAT |
| Cisco IOS (CLI) | **Inicial (cero práctica)** | Nunca has entrado a la CLI |
| Switching avanzado (STP, EtherChannel) | **Inicial** | |
| Linux | **Inicial** | No lo usas |
| Virtualización y servidores | **Inicial** | Nunca los has usado |
| Scripting (PowerShell, Bash, Python) | **Básico** | Ejecutas y ajustas scripts de otros |
| Despliegue de Windows (Sysprep, Clonezilla) | **Básico sólido** | Conoces el propósito y estás aplicándolo en un proyecto real |
| Automatización (Ansible) | **Básico, en lo conceptual** | Entiendes el modelo, pero aún no lo dominas en la práctica |
| Seguridad (acceso remoto) | **Básico sólido** | Tienes buen criterio sobre VPN frente a exponer puertos |

### Conclusión
Tienes **buena intuición práctica de soporte** y conoces los conceptos que más se usan en el día a día. Te faltan **fundamentos teóricos** (capas OSI, subnetting, NAT) y **práctica en la línea de comandos**: Cisco IOS, Linux y máquinas virtuales.

Es un perfil típico de quien aprendió resolviendo problemas. Lo bueno es que avanzarás rápido en todo lo práctico. El riesgo es construir sobre bases incompletas, por eso el roadmap refuerza primero los fundamentos.

## ⚠️ Riesgos detectados

1. **Tienes acceso administrativo a la red de producción, pero aún no conoces su topología ni la CLI de Cisco.** Es la situación más peligrosa del diagnóstico: un comando equivocado puede dejar sin red a toda la institución. Hasta terminar la Fase 1 del roadmap, en producción usa **solo comandos `show`**, y nunca entres al modo `configure terminal`.
2. **Puede que no existan respaldos de las configuraciones.** Lo primero que harás es respaldarlas, aunque sea copiando y pegando el resultado de `show running-config` en archivos de texto.
3. **Tus proyectos actuales (Clonezilla, Ansible, NetBird) dependen de conocimientos que aún te faltan:** DHCP/PXE para clonar por red, Linux para el nodo de control de Ansible y subredes y NAT para el acceso remoto. El roadmap integra esos temas en el momento en que tus proyectos los necesitan.

## Actualización del 9 de noviembre: contraste con el resumen de sesiones

Se recibió un resumen de 12 sesiones de trabajo (del 29 de octubre al 6 de noviembre). Confirma la mayoría de los hallazgos del cuestionario y corrige tres.

### Correcciones
| Área | Antes | Ahora | Motivo |
|---|---|---|---|
| Scripting y programación | Básico | **Intermedio o avanzado** | Tu formación es en desarrollo de software. Lees y ajustas scripts de PowerShell y Python y manejas datos en CSV. Lo que te falta es **scripting de administración de sistemas**, no saber programar |
| Servidores y contenedores | Inicial | **Básico o intermedio** | Despliegas aplicaciones en un VPS con Dokploy. Falta virtualización local (VMs) para laboratorios |
| Cisco IOS | Inicial | **Inicial con algo de práctica** | Configuraste una llave SSH en un switch en pocos minutos. La CLI más allá de lo básico sigue pendiente |

### Hallazgos confirmados o nuevos
- **La brecha mayor sigue siendo redes:** VLANs y troncales en la práctica, DHCP (agotamiento, servidores en conflicto), NAT, SNMP, LLDP, velocidad y dúplex.
- **El Wi-Fi es una brecha con impacto inmediato:** roaming, solapamiento entre APs, canales y medición por zonas.
- **Nueva brecha en gestión de credenciales:** no tienes la contraseña del switch núcleo (la tiene otro administrador), compartiste una contraseña en texto plano y no hay bóveda de contraseñas. Es un riesgo de continuidad, no solo técnico.
- **Fortalezas que el cuestionario no medía:** planeación por fases con pilotos incrementales, criterio para evaluar herramientas por licencia, costo y reversibilidad, y redacción de solicitudes para las directivas.

### Conclusión actualizada
Eres **un desarrollador que está asumiendo infraestructura**. La parte de automatización (Git, YAML, Ansible, scripts, contenedores) avanzará rápido. Redes, Wi-Fi y operación segura necesitan más tiempo y práctica guiada. El roadmap refleja ese desequilibrio.

## Volver a medir

Repite este diagnóstico al terminar cada fase. Al cerrar la Fase 1 deberías responder correctamente las preguntas 1, 4, 7, 8, 9 y 14.
