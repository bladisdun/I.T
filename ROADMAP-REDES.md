# Roadmap: planificación y levantamiento de redes (de 0 a 100)

## Perfil de partida

| Aspecto | Situación |
|---|---|
| Nivel medido | **Básico con buena intuición práctica.** Ver [DIAGNOSTICO-INICIAL.md](DIAGNOSTICO-INICIAL.md) |
| Fortalezas | Diagnóstico de DHCP y DNS a nivel usuario, concepto de VLAN e inter-VLAN, Sysprep, Ansible (concepto), criterio sobre VPN frente a abrir puertos |
| Vacíos | Subnetting, diferencia entre capa 2 y capa 3, NAT, STP, CLI de Cisco, Linux, virtualización y scripting propio |
| Rol actual | Soporte técnico / TI en una institución educativa, **con acceso administrativo** a la red |
| Ecosistema | **Cisco** (en el laboratorio y en la red real) |
| Proyectos en curso | Clonado de equipos (Sysprep y Clonezilla), Ansible para las salas de sistemas, acceso remoto (NetBird) |
| Dedicación | 6–10 h/semana (el plan asume **8 h/semana**) |
| Plazo | Sin prisa: se prioriza la **profundidad** |
| Estilo de aprendizaje | Videos, libros y práctica primero |
| Objetivo | Asumir la red de tu institución, certificarte y poder ejercer en otra empresa |

**Duración estimada:** unas **61 semanas (14 meses)** hasta un nivel profesional sólido con CCNA. Después sigue una fase abierta hacia CCNP.

---

## Principios del plan

1. **Primero, no romper nada.** Tienes acceso administrativo, pero aún no conoces la CLI ni la topología. Hasta terminar la Fase 1, en producción usas **solo comandos `show`**. Los cambios se hacen en el laboratorio.
2. **Ruta Cisco de principio a fin:** CCNA y luego CCNP Enterprise. Lo que aprendas lo aplicas directamente en tu red.
3. **Dos pistas en paralelo.** **Redes**, que es la pista principal (unas 6,5 h/semana), y **Sistemas** (unas 1,5 h/semana): Linux, virtualización, PowerShell y Ansible. La pista de Sistemas cubre vacíos del diagnóstico y es la base que necesitan tus proyectos de clonado y automatización.
4. **Profundidad antes que velocidad.** Cada fase tiene semanas de consolidación sin temas nuevos, y el examen se presenta solo cuando dominas el temario.
5. **Ciclo de estudio "práctica primero":**
   1. **Intenta:** abre el laboratorio y explora el tema (15–20 min).
   2. **Mira:** el video del tema.
   3. **Profundiza:** el capítulo del libro, para entender el porqué.
   4. **Reconstruye:** repite el laboratorio desde cero, sin guía.
   5. **Fija:** pasa lo aprendido a tarjetas de Anki.
6. **Tus proyectos reales son laboratorios guiados.** Cada tema se conecta con el proyecto de trabajo que lo necesita (ver la tabla de integración más abajo).
7. **Mide tu avance:** repite el [diagnóstico](DIAGNOSTICO-INICIAL.md) al cerrar cada fase.

### Semana tipo (8 h)

| Día | Actividad | Pista | Tiempo |
|---|---|---|---|
| Lun | Explorar el laboratorio y ver el video del tema | Redes | 1,5 h |
| Mar | Libro y tarjetas Anki | Redes | 1,5 h |
| Mié | Linux, VMs, PowerShell o Ansible | **Sistemas** | 1,5 h |
| Jue | Reconstruir el laboratorio desde cero, sin guía | Redes | 1,5 h |
| Sáb | Laboratorio integrador o tarea aplicada en la red real | Redes | 2 h |
| Diario | Anki y 1 ejercicio de subnetting | Redes | 10 min |

---

## Fase 0: Preparación y protección de la red real (semanas 1–3)

**Objetivo:** dejar listo el entorno de estudio y asegurar que la red de producción tenga respaldo antes de que aprendas a tocarla.

### Entorno
- [ ] Crear una cuenta en **Cisco Networking Academy** e instalar **Packet Tracer**.
- [ ] Instalar **Wireshark**, **Anki**, **draw.io**, **PuTTY** y un editor de notas (Obsidian o Notion).
- [ ] Instalar **VirtualBox** (o activar Hyper-V) y crear tu **primera VM con Ubuntu Server**. Es el primer paso de la pista de Sistemas.
- [ ] Conseguir un **cable de consola** (USB a RJ45) y entrar por consola a un equipo de tu laboratorio. Practica solo `enable`, `show version`, `show running-config`, `show ip interface brief` y `exit`.

### Protección de la red real (semanas 2–3)
- [ ] Contarle tu plan a tu jefe y acordar por escrito qué puedes tocar y qué no.
- [ ] **Inventario**: modelo, número de serie, versión de IOS y ubicación de cada equipo del rack.
- [ ] **Respaldo de configuraciones**: en cada equipo de producción, ejecuta `terminal length 0` y `show running-config`, y guarda la salida en un archivo con fecha (`switch-core_2026-11-15.txt`). Son comandos de solo lectura.
- [ ] Guardar las credenciales en un gestor seguro (Bitwarden o KeePass), nunca en texto plano.
- [ ] Completar el laboratorio físico si te falta algo (de segunda mano): 2 switches Catalyst capa 2, 1 switch capa 3, 2 routers ISR y 1 AP.

**Entregable:** inventario y respaldos de toda la red real guardados en un lugar seguro (no en un repositorio público), y laboratorio operativo.

---

## Fase 1: Fundamentos sólidos (semanas 4–15)

**Objetivo:** cerrar los vacíos del diagnóstico y entender cómo viaja un paquete de extremo a extremo.

### Pista Redes

| Semanas | Tema | Énfasis según el diagnóstico |
|---|---|---|
| 4–5 | Modelos OSI y TCP/IP, encapsulamiento | **Capa 2 frente a capa 3**: qué hace un switch (MAC) y qué hace un router (IP). Es tu vacío conceptual principal |
| 6 | Ethernet, direcciones MAC, tabla MAC, ARP | Ver con Wireshark cómo ARP une la capa 3 con la capa 2 |
| 7 | Medios físicos y cableado | Ponchar y probar cables; tipos de fibra y transceptores SFP |
| 8–10 | **IPv4 y subnetting desde cero** | Binario, máscaras, el método del "bloque mágico", VLSM. Práctica diaria hasta hacerlo en menos de 1 minuto |
| 11 | DHCP, DNS, **NAT/PAT**, TCP y UDP | Ya dominas los síntomas de DHCP y DNS; ahora toca el protocolo por dentro. NAT es tema nuevo |
| 12 | IPv6 básico | |
| 13 | **Cisco IOS** en el laboratorio | Modos, `show`, configuración básica, SSH, contraseñas, guardar y respaldar |
| 14–15 | **Consolidación** | Repaso del *Day 1–15* de Jeremy, repetir el diagnóstico y rehacer los laboratorios difíciles |

### Pista Sistemas: Linux y virtualización
- Terminal Linux: navegación, archivos, permisos, usuarios, `sudo`, `apt` y editar con `nano`.
- Redes en Linux: `ip a`, `ip route`, `ping`, `ss`, `dig` y la configuración con netplan.
- SSH con llaves (lo necesitarás para Ansible).
- Virtualización: crear, clonar y tomar snapshots de VMs, y tipos de red virtual (NAT, puente, red interna).
- **Recurso:** *Linux Journey* (linuxjourney.com, gratuito) y la serie de NetworkChuck sobre Linux.

### En tu trabajo (solo lectura)
- Con los comandos `show`, documentar **rangos IP, gateway, servidor DHCP y VLANs**. Es la información que hoy te falta de tu red.
- Dibujar el **diagrama lógico y físico** con `show cdp neighbors detail`.
- Rastrear el PC de un usuario hasta su puerto de switch: obtén su MAC y búscala con `show mac address-table`.

### Recursos
- **Videos:** Jeremy's IT Lab, *Free CCNA* (días 1–15).
- **Libro:** *CCNA 200-301 Official Cert Guide, Vol. 1* (Odom), partes I–III.
- **Subnetting:** subnettingpractice.com y subnetipv4.com.

**Hito de salida:**
- Respondes bien las preguntas 1, 4, 7, 8, 9 y 14 del diagnóstico.
- Haces un subnetting en menos de 1 minuto.
- Tienes el diagrama completo de la red real.
- Administras una VM Linux por SSH.

---

## Fase 2: CCNA 200-301 (semanas 16–39)

**Objetivo:** dominar switching, routing, servicios, seguridad y automatización, y aprobar el CCNA.

| Semanas | Bloque | Temas clave | Laboratorio | En tu trabajo |
|---|---|---|---|---|
| 16–19 | Switching | VLANs, trunks 802.1Q, DTP, VTP, CDP/LLDP, inter-VLAN routing | 3 VLANs (administrativos, docentes, estudiantes) | Documentar VLANs y trunks reales |
| 20–22 | Redundancia L2 | **STP y RSTP** (vacío del diagnóstico), PortFast, BPDU Guard, EtherChannel | Topología triangular; forzar el root bridge; provocar un bucle a propósito **solo en el laboratorio** | Identificar el root bridge real |
| 23–26 | Routing | Tabla de enrutamiento, rutas estáticas, **OSPFv2**, HSRP | 2 routers y un switch L3 con OSPF y HSRP | Leer `show ip route` real |
| 27–28 | Servicios IP | NAT/PAT, DHCP (y relay), NTP, SNMP, Syslog, QoS, TFTP | NAT y DHCP relay | Ubicar NAT, DHCP y NTP reales |
| 29–30 | Seguridad | ACL, port security, DHCP snooping, DAI, AAA, conceptos de VPN y 802.1X | Aislar estudiantes de la red administrativa con ACL | Auditar qué controles existen |
| 31 | Inalámbricas | 802.11, WLC, WPA2/WPA3, SSID por VLAN | AP con 2 SSID en 2 VLANs | Mapear SSID y VLANs reales |
| 32 | Automatización | SDN, REST API, JSON/YAML, Ansible | API del Cisco DevNet Sandbox con Postman | Conecta con la pista de Sistemas |
| 33–36 | **Consolidación** | Reconstruir la topología integradora desde cero; resolver fallas inyectadas | — | — |
| 37–39 | Simulacros y examen | Boson ExSim-Max; reserva con 85–90 % constante | — | — |

### Pista Sistemas: scripting y automatización
- **PowerShell** (semanas 16–26): variables, bucles, funciones, `Get-NetIPConfiguration`, `Test-NetConnection`, ejecución remota con WinRM. Meta: pasar de ejecutar scripts de otros a **escribir los tuyos**, por ejemplo uno que haga un inventario de las salas.
- **Ansible** (semanas 27–39): nodo de control Linux, inventarios, playbooks y conexión a Windows por WinRM o SSH. Primero en VMs y después en un **piloto de 2–3 PCs** de una sala.
- **Recursos:** *PowerShell in a Month of Lunches* (libro), *Ansible for DevOps* (Jeff Geerling, libro) y su serie de videos gratuita.

### Recursos de redes
- **Videos:** Jeremy's IT Lab (curso completo).
- **Libros:** *CCNA 200-301 Official Cert Guide*, Vol. 1 y 2.
- **Práctica:** tus equipos físicos, Packet Tracer y Cisco Modeling Labs Free.
- **Simulacros:** Boson ExSim-Max.

> Antes de reservar, verifica en el sitio de Cisco la versión vigente del examen y su precio.

**Hito de salida:** **CCNA aprobado**, topología integradora documentada y primer playbook de Ansible funcionando en el piloto.

**En tu trabajo:** recién aquí empiezas a hacer **cambios menores en producción**, siempre con respaldo previo, ventana de mantenimiento y plan de rollback (ver las reglas de oro).

---

## Fase 3: Planificación y diseño de redes (semanas 40–49)

**Objetivo:** pasar de configurar equipos a **diseñar una red completa** para cualquier entorno.

### 3.1 Metodología de proyecto
- Levantamiento de requerimientos: usuarios, aplicaciones, crecimiento a 3–5 años, presupuesto, restricciones y criticidad.
- Ciclo **PPDIOO / PBM** y visita técnica (*site survey*).

### 3.2 Cableado estructurado
- Normas **TIA-568**, **TIA-569**, **TIA-606**, **TIA-607** e **ISO/IEC 11801**.
- Subsistemas, límite de 90 m + 10 m, racks, patch panels, certificación frente a verificación y etiquetado.

### 3.3 Diseño lógico (enfoque Cisco)
- Modelo jerárquico y *collapsed core* (lo más probable en tu institución).
- **Plan IP y de VLANs** por función: administración, docentes, estudiantes, **salas de sistemas**, invitados, VoIP, cámaras e IoT.
- Redundancia: EtherChannel, HSRP, StackWise y doble ISP.
- Dimensionamiento: sobresuscripción de uplinks, **presupuesto de PoE** y UPS.
- Ciclo de vida de los equipos: fechas de **End-of-Life / End-of-Support** de Cisco.
- **Diseño para el despliegue de imágenes**: VLAN de las salas, **PXE**, DHCP con opciones 66/67 o `ip helper-address`, y efecto del multicast de Clonezilla en los switches (IGMP snooping).

### 3.4 Diseño Wi-Fi
- Diseño por cobertura frente a capacidad, plan de canales, potencia, roaming y densidad de AP.

### 3.5 Documentación y presupuesto
- Diagramas (draw.io con iconos Cisco), **IPAM** (NetBox), BOM, cronograma y plan de rollback.

### Recursos
- *Top-Down Network Design* (Priscilla Oppenheimer), charlas de Cisco Live (*on-demand library*), guías **Cisco Validated Designs** de campus y guías de cableado de Panduit o Siemon.

### Entregable estrella
**Propuesta de rediseño de la red de tu institución:** diagnóstico actual, diseño físico y lógico, plan IP/VLAN (incluidas las salas y el despliegue de imágenes), Wi-Fi, BOM con costos y plan de migración por fases.

---

## Fase 4: Seguridad, operación y monitoreo (semanas 50–61)

- **Hardening de Cisco IOS**: SSH v2, AAA, `login block-for`, control de acceso a las líneas VTY y gestión fuera de banda.
- **Firewall perimetral**: pfSense u OPNsense en una VM (aquí aprovechas la pista de Sistemas).
- **Segmentación** y aislamiento de la red de invitados; portal cautivo.
- **Filtrado de contenido** por DNS (Cisco Umbrella, OpenDNS o Pi-hole).
- **Acceso remoto**: NetBird o WireGuard bien diseñado (ACL por grupo, mínimo privilegio) e IPsec site-to-site en routers ISR.
- **802.1X con RADIUS** y WPA2/WPA3-Enterprise.
- **Monitoreo** con Zabbix o LibreNMS por SNMP, alertas y Grafana; syslog centralizado.
- **Respaldos automáticos** de configuraciones con Oxidized (en una VM Linux) y Git. Reemplazan el respaldo manual de la Fase 0.
- **Automatización de red** con Ansible (módulos `cisco.ios`) para recopilar información y hacer cambios repetitivos.
- **Ciclo de vida de IOS**: actualizaciones seguras y avisos de seguridad de Cisco (PSIRT).
- **Troubleshooting** metódico, SPAN, `debug` con cuidado; gestión de cambios e ITIL.

### Consolidación (semanas 60–61)
Monta una réplica en el laboratorio, audítala y redacta su runbook (manual de operación).

**Hito de salida:** red réplica segura y monitoreada, con respaldos automáticos y runbook. En la red real: monitoreo y respaldos automáticos funcionando.

---

## Fase 5: Especialización y empleabilidad (semana 62 en adelante)

### Ruta principal: Cisco Enterprise
1. **CCNP Enterprise**: ENCOR (350-401) y un examen de concentración (**ENARSI** recomendado).
2. Al aprobar ENCOR obtienes la certificación *Cisco Certified Specialist – Enterprise Core*.

### Rama complementaria recomendada para ti: automatización
Encaja con tus proyectos de Ansible: Python (Netmiko, NAPALM), Ansible para red y **Cisco CCNA Automation** (antes DevNet Associate).

Otras ramas posibles: seguridad (CCNP Security, Fortinet), Wi-Fi (CWNA), MikroTik (MTCNA) o cloud (AZ-700, AWS Advanced Networking).

### Empleabilidad
- **Portafolio** en GitHub: diagramas, configuraciones sin datos sensibles, la propuesta de diseño, playbooks de Ansible y scripts de PowerShell.
- CV orientado a logros: "Automaticé el despliegue de N equipos de las salas de sistemas", "Diseñé la segmentación de la red institucional".

---

## Integración con tus proyectos actuales

| Proyecto | Qué necesita y en qué fase lo aprendes |
|---|---|
| **Sysprep y Clonezilla** (clonado de equipos) | Fase 1: DHCP y Linux básico. Fase 2: VLANs y DHCP relay. Fase 3: PXE e IGMP snooping para clonar por multicast |
| **Ansible para las salas** | Fase 1: Linux, SSH y VMs. Fase 2: PowerShell, WinRM y un piloto de Ansible. Fase 4: Ansible para equipos de red |
| **Acceso remoto (NetBird)** | Fase 1: NAT. Fase 2: ACL y conceptos de VPN. Fase 4: diseño seguro de acceso remoto |
| **Aplicación propia / VPS** | Pista de Sistemas: Linux y, en la Fase 4, Docker básico si lo necesitas |

---

## Adaptación a "cualquier entorno"

| Entorno | Rasgos clave de diseño |
|---|---|
| **Hogar / SOHO** | Router todo en uno, 1–2 VLANs, Wi-Fi mesh |
| **Pyme / oficina** | Collapsed core, firewall dedicado, VLANs por área, VPN, respaldo de ISP |
| **Colegio / campus** | Alta densidad Wi-Fi, filtrado de contenido, red de estudiantes aislada, salas de sistemas con despliegue de imágenes, 802.1X |
| **Empresa multisede** | Tres capas, OSPF, VPN site-to-site o SD-WAN, NOC y monitoreo |
| **Industrial / IoT** | Segmentación estricta OT/IT, alta disponibilidad |
| **Data center** | Spine-leaf, 10/25/100G, automatización |

---

## Línea de tiempo resumida

```
Sem  1–3   ███ Fase 0  Preparación y respaldo de la red real
Sem  4–15  ████████████ Fase 1  Fundamentos (más Linux y VMs)
Sem 16–39  ████████████████████████ Fase 2  CCNA (más PowerShell y Ansible)  ➜ EXAMEN
Sem 40–49  ██████████ Fase 3  Planificación y diseño  ➜ PROPUESTA REAL
Sem 50–61  ████████████ Fase 4  Seguridad y operación   ➜ MONITOREO Y RESPALDOS
Sem 62+    ███... Fase 5  CCNP Enterprise y automatización
```

## Reglas de oro en la red real

1. **Hasta terminar la Fase 1: solo comandos `show`.** Nunca entres a `configure terminal` en producción.
2. Ningún cambio sin autorización, sin respaldo previo y sin plan de rollback.
3. Prueba todo primero en el laboratorio.
4. En cambios remotos riesgosos, usa `reload in 10` como red de seguridad, y cancélalo con `reload cancel` si todo salió bien.
5. Haz los cambios en ventanas de mantenimiento, avisando a los usuarios.
6. Documenta antes, durante y después.
7. Nunca subas configuraciones reales con contraseñas o IP públicas a un repositorio.

---

## Seguimiento de progreso

- [ ] Fase 0: laboratorio operativo, inventario y respaldos de la red real
- [ ] Fase 1: diagnóstico repetido con las preguntas 1, 4, 7, 8, 9 y 14 correctas; diagrama de la red real; VM Linux administrada por SSH
- [ ] Fase 2: CCNA aprobado y piloto de Ansible funcionando
- [ ] Fase 3: propuesta de diseño presentada
- [ ] Fase 4: monitoreo y respaldos automáticos en producción
- [ ] Fase 5: ENCOR aprobado y portafolio publicado
