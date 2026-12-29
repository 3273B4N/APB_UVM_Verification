# Mapa de Registros: 

* **Dirección Base (Base Address):** 
* **Interfaz de Bus:** APB 
* **Ancho de Datos:** 32 bits
* **Endianness:** Little-Endian
* **Archivo RTL:** `src/[nombre_del_modulo]_regs.sv`

---

## 1. Resumen de Registros

| Offset | Nombre | Acceso | Valor de Reset | Descripción |
| :--- | :--- | :---: | :---: | :--- |
| `0x00` | [`CTRL`](#0x00---ctrl-registro-de-control) | R/W | `0x0000_0000` | Registro de control principal |
| `0x04` | [`STATUS`](#0x04---status-registro-de-estado) | RO | `0x0000_0000` | Banderas de estado del módulo |
| `0x08` | [`IFLAG`](#0x08---irq_en-habilitación-de-interrupciones) | W1C | `0x0000_0000` | Bandera de lecturas |
| `0x0C` | [`CMD`](#0x0c---data_in-datos-de-entrada) | WO | `0x0000_0000` | Buffer de escritura de datos |

> **Convenciones de Acceso:**
> * **R/W:** Lectura y Escritura (Read/Write)
> * **RO:** Solo Lectura (Read-Only)
> * **WO:** Solo Escritura (Write-Only)
> * **W1C:** Escritura de '1' para limpiar (Write-1-to-Clear)
> * **RSVD:** Reservado (Leer devuelve `0`, escribir no tiene efecto)

---

## 2. Detalle de Registros

### `0x00` - `CTRL` (Registro de Control)
Configura el comportamiento operativo del periférico.

* **Offset:** `0x00`
* **Reset:** `0x0000_0000`


| Bits | Campo | Acceso | Reset | Descripción |
| :---: | :--- | :---: | :---: | :--- |
| `0` | `EN` | R/W | `0x0` | Enable |
| `3:1` | `MODE` | R/W | `0x0` | **Modo de operación:**Pendiente |
| `31:16` | `TRESH` | R/W | `0` | Threshold |

---

### `0x04` - `STATUS` (Registro de Estado)
Refleja el estado actual del periferico

* **Offset:** `0x04`
* **Reset:** `0x0000_0000`


| Bits | Campo | Acceso | Reset | Descripción |
| :---: | :--- | :---: | :---: | :--- |
| `0` | `BUSY` | RO | `0x0` | Ocupado, controlado por hardware |
| `7:4` | `CODE` | RO | `0` | Codigo de ocupado |

---

### `0x08` - `IFLAG` (Registro de Estado)
Banderas de lectura del modulo

* **Offset:** `0x08`
* **Reset:** `0x0000_0000`


| Bits | Campo | Acceso | Reset | Descripción |
| :---: | :--- | :---: | :---: | :--- |
| `0` | `DONE` | W1C | `0x0` | Termino/No terminó |

---

### `0x0C` - `START` (Registro de Estado)
Bandera de inicio

* **Offset:** `0x0C`
* **Reset:** `0x0000_0000`


| Bits | Campo | Acceso | Reset | Descripción |
| :---: | :--- | :---: | :---: | :--- |
| `0` | `START` | WO | `0x0` | Se aserta con escrituras, en lecturas es 0 |

---




## 3. Notas de Implementación y Temporización

