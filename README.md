# Registro de Vecinos.

Este proyecto implementa un contrato inteligente en Move para la blockchain de Sui, diseñado para gestionar un registro de vecinos en una comunidad. El contrato permite crear un registro, agregar vecinos, actualizar nombres, eliminar vecinos, consultar la cantidad de vecinos registrados, y buscar vecinos por email.

--------------

## Descripción

El módulo registro_vecinos::registro_vecinos es un contrato inteligente escrito en Move para la blockchain de Sui. Permite gestionar un registro de vecinos, donde cada vecino tiene datos personales (nombre, edad), una dirección (calle, número, ciudad), y datos de contacto (teléfono, email). El contrato incluye funciones para crear un registro, agregar vecinos, actualizar nombres, eliminar vecinos, consultar la cantidad de vecinos, y buscar vecinos por email.
El contrato está diseñado para ser simple pero funcional, con validaciones básicas como verificar que la edad sea mayor a 0 y que el email contenga un símbolo @.

## Dependencias

El contrato utiliza los siguientes módulos estándar de Move y Sui:

```bash
std::string::String: Para manejar cadenas de texto.
std::vector: Para gestionar listas dinámicas de vecinos.
sui::tx_context::TxContext: Para acceder al contexto de la transacción (por ejemplo, el remitente).
sui::transfer: Para transferir objetos a direcciones.
sui::object::UID: Para generar identificadores únicos para objetos.
```

**Nota:** Algunas importaciones generan advertencias de duplicate_alias porque los módulos están disponibles por defecto en Sui. El atributo `#[allow(duplicate_alias)]` se usa para suprimir estas advertencias.

--------------

## Estructura del Contrato
El contrato define los siguientes structs:

**DatosPersonales:** Contiene el nombre (String) y la edad (u8) de un vecino. Tiene habilidades store y drop.

**Direccion:** Contiene la calle (String), número (u64), y ciudad (String). Tiene habilidades store y drop.

**Contacto:** Contiene el teléfono (String) y el email (String). Tiene habilidades store y drop.

**Vecino:** Combina DatosPersonales, Direccion, y Contacto. Tiene habilidades store y drop.

**RegistroVecinos:** Almacena un identificador único (id: UID) y un vector de vecinos (vecinos: vector<Vecino>). Tiene habilidades key y store.

--------------

## Funciones Disponibles

Crea un nuevo registro vacío (RegistroVecinos) y lo transfiere al remitente de la transacción:
```bash
crear_registro(ctx: &mut TxContext)
```

Agrega un vecino al registro con validaciones (edad > 0, email válido):
```bash
agregar_vecino(registro: &mut RegistroVecinos, nombre: String, edad: u8, calle: String, numero: u64, ciudad: String, telefono: String, email: String)
```

Actualiza el nombre de un vecino en el índice especificado:
```bash
actualizar_nombre(registro: &mut RegistroVecinos, indice: u64, nuevo_nombre: String)
```

Elimina un vecino del registro en el índice especificado:
```bash
eliminar_vecino(registro: &mut RegistroVecinos, indice: u64)
```

Devuelve la cantidad de vecinos en el registro:
```bash
cantidad_vecinos(registro: &RegistroVecinos): u64
```

Verifica si existe un vecino con el email proporcionado:
```bash
buscar_vecino_por_email(registro: &RegistroVecinos, email: String): bool
```

Función interna que valida si un email contiene un símbolo @:
```bash
verificar_email(email: &String): bool
```
--------------

## Requisitos Previos.

Sui CLI: Instala el cliente de Sui (versión 1.30.1 o superior recomendada).
Billetera Sui: Configura una billetera con fondos en la testnet de Sui.
Entorno de Desarrollo: GitHub Codespaces, VS Code, o un entorno local con Rust y Sui CLI.
Fondos de Testnet: Necesitarás SUI tokens en la testnet para pagar el gas de las transacciones.

--------------

## Cómo Usar el Contrato.
**1. Compilar el Contrato.**

Asegúrate de que el archivo Move.toml y sources/registro_vecinos.move estén en el directorio del proyecto. Compila el código:
`sui move build`

Esto verifica que no haya errores de compilación.

--------------

**2. Publicar el Contrato.**

Publica el contrato en la testnet de Sui:
```bash
sui client publish --gas-budget 100000000
```

Anota el Package ID que aparece en la salida (por ejemplo, 0x123...).
Esto genera un nuevo paquete que contiene el módulo registro_vecinos.

--------------

**3. Crear un Registro**

Crea un nuevo objeto RegistroVecinos:
```bash
sui client call \
--package <PACKAGE_ID> \
--module registro_vecinos \
--function crear_registro \
--gas-budget 10000000
```

Anota el ObjectID del objeto RegistroVecinos creado (en el campo created de la salida).

--------------

**4. Agregar Vecinos**

Agrega uno o más vecinos al registro. Ejemplo para agregar un vecino:
```bash
sui client call \
--package <PACKAGE_ID> \
--module registro_vecinos \
--function agregar_vecino \
--args <REGISTRO_OBJECT_ID> "Juan Perez" 30 "Av. Principal" 123 "Ciudad Ejemplo" "123456789" "juan@paismx.com" \
--gas-budget 10000000
```

Repite este comando con diferentes datos para agregar más vecinos. Por ejemplo:
```bash
sui client call \
--package <PACKAGE_ID> \
--module registro_vecinos \
--function agregar_vecino \
--args <REGISTRO_OBJECT_ID> "Maria Lopez" 25 "Calle Secundaria" 456 "Ciudad Ejemplo" "987654321" "maria@paismx.com" \
--gas-budget 10000000
```

--------------

**5. Actualizar Nombre de un Vecino.**

Actualiza el nombre de un vecino en un índice específico (por ejemplo, índice 0):
```bash
sui client call \
--package <PACKAGE_ID> \
--module registro_vecinos \
--function actualizar_nombre \
--args <REGISTRO_OBJECT_ID> 0 "Juan Gonzalez" \
--gas-budget 10000000
```

**Nota:** Asegúrate de que el índice sea válido (menor que la cantidad de vecinos).

--------------

**6. Eliminar un Vecino.**

Elimina un vecino en un índice específico (por ejemplo, índice 1):
```bash
sui client call \
--package <PACKAGE_ID> \
--module registro_vecinos \
--function eliminar_vecino \
--args <REGISTRO_OBJECT_ID> 1 \
--gas-budget 10000000
```

**Nota:** Verifica que el índice sea válido para evitar errores.

--------------

**7. Consultar Cantidad de Vecinos.**

Consulta el número de vecinos en el registro:
```bash
sui client call \
--package <PACKAGE_ID> \
--module registro_vecinos \
--function cantidad_vecinos \
--args <REGISTRO_OBJECT_ID> \
--gas-budget 10000000
```

La salida mostrará el número de vecinos en el campo results.

--------------

**8. Buscar Vecino por Email.**

Verifica si un vecino con un email específico está registrado:
```bash
sui client call \
--package <PACKAGE_ID> \
--module registro_vecinos \
--function buscar_vecino_por_email \
--args <REGISTRO_OBJECT_ID> "juan@paismx.com" \
--gas-budget 10000000
```

La salida devolverá true si el email existe o false si no.

--------------

## Notas Importantes.

**Validaciones:**

La función `agregar_vecino` valida que la edad sea mayor a 0 y que el email contenga un @.

Las funciones `actualizar_nombre` y `eliminar_vecino` no validan el índice. Si el índice es inválido, la transacción fallará. Considera agregar validaciones como:
```bash
assert!(indice < vector::length(&registro.vecinos), 3);
```

```bash
Gas Budget: El valor --gas-budget 10000000 es un estimado. Si encuentras errores de "gas insuficiente", aumenta el valor (por ejemplo, a 20000000).
```

--------------

**Límite de Almacenamiento:**

El vector vecinos puede crecer, pero está limitado por el tamaño máximo de un objeto en Sui. Para grandes cantidades de vecinos, considera usar `sui::table` en lugar de vector.

--------------

**Advertencias de `duplicate_alias`:**

 El atributo `#[allow(duplicate_alias)]` suprime advertencias por imports redundantes. Si prefieres un código sin advertencias, elimina los use redundantes (por ejemplo, `std::vector` y `sui::object::Self`).

 --------------

## Limitaciones.

**Validación de Índices:**

Las funciones `actualizar_nombre` y `eliminar_vecino` no verifican si el índice es válido, lo que puede causar errores en tiempo de ejecución.

--------------

**Validación de Email:** 

La función `verificar_email` solo comprueba la presencia de un @.

--------------

**Escalabilidad:** 

El uso de un vector para almacenar vecinos puede ser ineficiente para grandes cantidades de datos.