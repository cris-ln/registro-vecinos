#[allow(duplicate_alias)]
module registro_vecinos::registro_vecinos {
    use std::string::{Self, String};
    use std::vector;
    use sui::tx_context::TxContext;
    use sui::transfer;
    use sui::object::{Self, UID};

    /// Datos personales del vecino
    public struct DatosPersonales has store, drop {
        nombre: String,
        edad: u8
    }

    /// Dirección del vecino
    public struct Direccion has store, drop {
        calle: String,
        numero: u64,
        ciudad: String
    }

    /// Información de contacto del vecino
    public struct Contacto has store, drop {
        telefono: String,
        email: String
    }

    /// Registro individual de un vecino
    public struct Vecino has store, drop {
        datos: DatosPersonales,
        direccion: Direccion,
        contacto: Contacto
    }

    /// Registro general de la comunidad
    public struct RegistroVecinos has key, store {
        id: UID,
        vecinos: vector<Vecino>
    }

    /// Crear registro vacío
    public fun crear_registro(ctx: &mut TxContext) {
        let registro = RegistroVecinos {
            id: object::new(ctx),
            vecinos: vector::empty<Vecino>()
        };
        transfer::transfer(registro, tx_context::sender(ctx));
    }

    /// Agregar vecino con validaciones
    public fun agregar_vecino(
        registro: &mut RegistroVecinos,
        nombre: String,
        edad: u8,
        calle: String,
        numero: u64,
        ciudad: String,
        telefono: String,
        email: String
    ) {
        assert!(edad > 0, 1); // Edad debe ser mayor a 0
        assert!(verificar_email(&email), 2); // Email válido

        let nuevo_vecino = Vecino {
            datos: DatosPersonales { nombre, edad },
            direccion: Direccion { calle, numero, ciudad },
            contacto: Contacto { telefono, email }
        };
        vector::push_back(&mut registro.vecinos, nuevo_vecino);
    }

    /// Actualizar nombre
    public fun actualizar_nombre(registro: &mut RegistroVecinos, indice: u64, nuevo_nombre: String) {
        let vecino_ref = &mut vector::borrow_mut(&mut registro.vecinos, indice).datos;
        vecino_ref.nombre = nuevo_nombre;
    }

    /// Eliminar vecino
    public fun eliminar_vecino(registro: &mut RegistroVecinos, indice: u64) {
        vector::remove(&mut registro.vecinos, indice);
    }

    /// Consultar cantidad de vecinos
    public fun cantidad_vecinos(registro: &RegistroVecinos): u64 {
        vector::length(&registro.vecinos)
    }

    /// Buscar vecino por email
    public fun buscar_vecino_por_email(registro: &RegistroVecinos, email: String): bool {
        let mut i = 0;
        let total = vector::length(&registro.vecinos);
        while (i < total) {
            let vecino_ref = vector::borrow(&registro.vecinos, i);
            if (vecino_ref.contacto.email == email) {
                return true
            };
            i = i + 1;
        };
        false
    }

    /// Función interna para verificar email (muy simple)
    fun verificar_email(email: &String): bool {
        // Validación mínima: que contenga '@'
        let email_bytes = string::as_bytes(email);
        let mut i = 0;
        while (i < vector::length(email_bytes)) {
            if (*vector::borrow(email_bytes, i) == 64u8) { // 64u8 es '@' en ASCII
                return true
            };
            i = i + 1;
        };
        false
    }
}