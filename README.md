# eERC20 Real World Assets (RWA) - Ejemplos y Casos de Uso

Proyecto completo de implementación y exploración del estándar **eERC20 (Encrypted ERC20)** de Avalanche, con enfoque en **Real World Assets (RWA)** y casos de uso no convencionales.

## 📋 Tabla de Contenidos

- [¿Qué es eERC20?](#qué-es-eerc20)
- [Características Principales](#características-principales)
- [Arquitectura del Proyecto](#arquitectura-del-proyecto)
- [Instalación y Configuración](#instalación-y-configuración)
- [Contratos Implementados](#contratos-implementados)
- [Casos de Uso RWA](#casos-de-uso-rwa)
- [Guías de Uso](#guías-de-uso)
- [Consideraciones de Seguridad](#consideraciones-de-seguridad)
- [Referencias y Recursos](#referencias-y-recursos)

## ¿Qué es eERC20?

**eERC20** es un estándar de token desarrollado por Ava Labs que combina:

- **Tokens ERC20 estándar** con funcionalidad conocida
- **Encriptación homomórfica** para balances privados
- **Pruebas de conocimiento cero (ZK proofs)** para verificación sin revelar información
- **Privacidad por defecto** donde solo el propietario conoce su balance

### ¿Por qué eERC20?

En blockchain públicas tradicionales, **todos los balances y transacciones son visibles**. Esto genera problemas para:

- ✅ **Empresas**: No quieren revelar estrategias financieras
- ✅ **Inversores institucionales**: Necesitan confidencialidad en sus posiciones
- ✅ **Compliance**: Requieren privacidad pero con auditoría
- ✅ **RWA (Real World Assets)**: Activos reales necesitan privacidad comercial

eERC20 soluciona esto permitiendo transacciones privadas mientras mantiene la transparencia necesaria para auditoría y regulación.

## Características Principales

### 🔐 Privacidad Total

- Balances encriptados usando criptografía de curva elíptica (Baby Jubjub)
- Solo el propietario puede desencriptar su balance
- Las cantidades transferidas permanecen privadas

### 🧮 Encriptación Homomórfica

- Operaciones matemáticas sobre datos encriptados
- El contrato suma/resta balances SIN desencriptarlos
- Permite verificación sin revelar valores

### 🔍 Pruebas de Conocimiento Cero

- Demuestra validez de transacciones sin revelar detalles
- Verifica que tienes fondos suficientes sin mostrar tu balance
- Implementado con Groth16 ZK-SNARKs

### 👁️ Auditoría Opcional

- Rol de auditor puede ver todas las transacciones
- Cumplimiento regulatorio sin sacrificar privacidad de usuarios
- Balance entre privacidad y transparencia

## Arquitectura del Proyecto

```
condor_eerc20_hardhat/
├── contracts/                          # Contratos Solidity
│   ├── BasicEERC20.sol                 # Implementación básica
│   ├── AdvancedEERC20.sol              # Con pausable, burn, roles
│   ├── EERC20WithMetadata.sol          # Con metadata extendida
│   └── rwa/                            # Contratos RWA especializados
│       ├── RealEstateEERC20.sol        # Bienes raíces tokenizados
│       ├── PrivateBondEERC20.sol       # Bonos corporativos privados
│       ├── PrivateInvoiceEERC20.sol    # Factoring con privacidad
│       ├── CommodityEERC20.sol         # Commodities (oro, petróleo)
│       ├── CarbonCreditEERC20.sol      # Créditos de carbono
│       ├── PrivateFundEERC20.sol       # Fondos de inversión
│       ├── EquipmentCollateralEERC20.sol # Equipamiento industrial
│       └── IPEERC20.sol                # Propiedad intelectual
├── scripts/                            # Scripts de despliegue e interacción
│   ├── deploy/
│   │   ├── deploy-basic-eerc20.js
│   │   ├── deploy-rwa-contracts.js
│   │   ├── deploy-to-condor.js
│   │   └── deploy-to-fuji.js
│   └── interact/
│       ├── mint-and-transfer.js
│       ├── read-balances.js
│       ├── rwa-examples.js
│       └── encryption-demo.js
├── test/                               # Tests
│   └── BasicEERC20.test.js
├── eerc-sdk-reference/                 # SDK de referencia clonado
├── hardhat.config.js                   # Configuración de Hardhat
└── package.json

```

## Instalación y Configuración

### Requisitos Previos

- Node.js >= 18.0.0
- npm o pnpm
- Git

### Pasos de Instalación

1. **Clonar el repositorio**

```bash
git clone <tu-repositorio>
cd condor_eerc20_hardhat
```

2. **Instalar dependencias**

```bash
npm install
```

3. **Configurar variables de entorno**

Crea un archivo `.env` en la raíz:

```env
PRIVATE_KEY=tu_clave_privada_aqui
```

4. **Compilar contratos**

```bash
npm run compile
```

5. **Ejecutar tests**

```bash
npm test
```

## Contratos Implementados

### Contratos Básicos

#### 1. BasicEERC20

Implementación básica de eERC20 con funcionalidad de encriptación.

**Características:**
- Registro de usuarios con claves públicas
- Mint de tokens encriptados
- Transferencias con pruebas ZK (simplificadas)
- Consulta de balances encriptados

**Uso:**

```bash
npx hardhat run scripts/deploy/deploy-basic-eerc20.js --network condorchain
```

#### 2. AdvancedEERC20

Versión avanzada con características adicionales.

**Características:**
- Control de acceso basado en roles (MINTER, PAUSER, AUDITOR)
- Pausable para emergencias
- Funcionalidad de burn
- Trail de auditoría completo

#### 3. EERC20WithMetadata

Token con metadata extendida para RWA.

**Características:**
- Información del activo subyacente
- Metadata encriptada por usuario
- Gestión de estado del activo

## Casos de Uso RWA

### 🏠 1. Real Estate - Bienes Raíces Tokenizados

**Problema:** Inversores en bienes raíces no quieren revelar sus precios de compra, valoraciones o ingresos por alquiler a otros inversores.

**Solución eERC20:**
- Propiedad fraccionada privada
- Precio de compra encriptado
- Ingresos por alquiler confidenciales
- Mercado secundario sin revelar valoraciones

**Ejemplo:**

```solidity
// contracts/rwa/RealEstateEERC20.sol
// Tokeniza un edificio con 100 tokens = 100% del inmueble
```

**Cómo funciona:**
1. Emisor tokeniza un inmueble
2. Inversores se registran con sus claves públicas
3. Cada inversor mantiene privado su precio de compra
4. Pueden vender participaciones sin revelar valoraciones a otros
5. Ingresos por alquiler se actualizan de forma encriptada

### 💰 2. Private Bonds - Bonos Corporativos Confidenciales

**Problema:** Empresas quieren ofrecer diferentes tasas a diferentes inversores sin que todos conozcan los términos.

**Solución eERC20:**
- Tasa de interés personalizada por inversor
- Pagos de cupones encriptados
- Términos de financiamiento confidenciales

**Ejemplo:**

```solidity
// contracts/rwa/PrivateBondEERC20.sol
// Emisión de bonos con términos privados
```

**Cómo funciona:**
1. Empresa emite bonos
2. Cada tenedor registra su tasa de interés (encriptada)
3. Pagos de cupones son privados
4. Mercado secundario sin revelar yields
5. Competidores no ven términos de financiamiento

### 📄 3. Private Invoice - Factoring con Privacidad

**Problema:** Factoring requiere vender facturas, pero revelar deudores y montos expone información comercial sensible.

**Solución eERC20:**
- Deudor encriptado
- Monto de factura confidencial
- Descuentos aplicados privadamente

**Ejemplo:**

```solidity
// contracts/rwa/PrivateInvoiceEERC20.sol
// Mercado secundario de facturas privadas
```

**Cómo funciona:**
1. Acreedor tokeniza una factura
2. Deudor y monto permanecen encriptados
3. Factoring aplica descuento sin revelar a otros
4. Mercado secundario con privacidad de términos
5. Pago final confirmado de forma encriptada

### 🥇 4. Commodities - Oro, Petróleo, Materias Primas

**Problema:** Grandes traders no quieren revelar sus posiciones ni estrategias de trading.

**Solución eERC20:**
- Volúmenes privados
- Precios de compra confidenciales
- Costos de almacenamiento privados

**Ejemplo:**

```solidity
// contracts/rwa/CommodityEERC20.sol
// Trading privado de commodities
```

**Cómo funciona:**
1. Commodity tokenizado (ej: 1 token = 1 troy oz de oro)
2. Traders registran cantidades encriptadas
3. Precios de compra permanecen privados
4. Trading sin revelar estrategias
5. Costos de almacenamiento confidenciales

### 🌱 5. Carbon Credits - Créditos de Carbono Privados

**Problema:** Empresas deben cumplir regulaciones ambientales pero no quieren revelar su huella de carbono exacta.

**Solución eERC20:**
- Huella de carbono encriptada
- Volúmenes de créditos privados
- Compliance sin exponer estrategia

**Ejemplo:**

```solidity
// contracts/rwa/CarbonCreditEERC20.sol
// Trading y retiro de créditos con privacidad
```

**Cómo funciona:**
1. Proyecto de carbono emite créditos
2. Empresas registran su huella (encriptada)
3. Compran créditos sin revelar volúmenes
4. Retiran créditos para compliance
5. Reguladores pueden auditar si tienen rol

### 💼 6. Private Funds - Fondos de Inversión Tokenizados

**Problema:** Inversores institucionales necesitan participar en fondos sin revelar sus posiciones exactas.

**Solución eERC20:**
- NAV personalizado y privado
- Holdings confidenciales
- Retornos encriptados

**Ejemplo:**

```solidity
// contracts/rwa/PrivateFundEERC20.sol
// Participaciones de fondo con privacidad
```

**Cómo funciona:**
1. Fondo emite participaciones tokenizadas
2. Cada inversor tiene NAV encriptado
3. Distribuciones de retornos privadas
4. Fees calculados confidencialmente
5. Mercado secundario sin revelar posiciones

### 🏭 7. Equipment Collateral - Equipamiento Industrial

**Problema:** Empresas usan maquinaria como garantía para préstamos pero no quieren revelar valoraciones ni términos.

**Solución eERC20:**
- Valor del equipo encriptado
- Términos de préstamo confidenciales
- Reportes de condición privados

**Ejemplo:**

```solidity
// contracts/rwa/EquipmentCollateralEERC20.sol
// Préstamos colateralizados con equipamiento
```

**Cómo funciona:**
1. Equipamiento tokenizado
2. Valor y condición encriptados
3. Préstamo creado con términos privados
4. Inspecciones registradas confidencialmente
5. Ejecución de colateral si default

### 🧠 8. Intellectual Property - Propiedad Intelectual

**Problema:** Licenciar patentes, marcas o derechos de autor sin revelar términos de regalías a competidores.

**Solución eERC20:**
- Regalías encriptadas
- Términos de licencia confidenciales
- Ingresos por licencia privados

**Ejemplo:**

```solidity
// contracts/rwa/IPEERC20.sol
// Tokenización de propiedad intelectual
```

**Cómo funciona:**
1. IP tokenizada (patente, marca, copyright)
2. Licencias emitidas con términos encriptados
3. Pagos de regalías confidenciales
4. Mercado secundario de IP
5. Renovaciones y extensiones privadas

## Guías de Uso

### Desplegar Contratos

#### En CondorChain

```bash
npm run deploy:condor
```

#### En Fuji Testnet

```bash
npm run deploy:fuji
```

#### Todos los contratos RWA

```bash
npx hardhat run scripts/deploy/deploy-rwa-contracts.js --network condorchain
```

### Interactuar con Contratos

#### Mint y Transferencia

```bash
CONTRACT_ADDRESS=0x... npx hardhat run scripts/interact/mint-and-transfer.js --network condorchain
```

#### Leer Balances

```bash
CONTRACT_ADDRESS=0x... npx hardhat run scripts/interact/read-balances.js --network condorchain
```

#### Ejemplos de RWA

```bash
npx hardhat run scripts/interact/rwa-examples.js --network condorchain
```

#### Demostración de Encriptación

```bash
npx hardhat run scripts/interact/encryption-demo.js
```

### Ejecutar Tests

```bash
npm test
```

Para un test específico:

```bash
npx hardhat test test/BasicEERC20.test.js
```

## Cómo Funciona la Encriptación

### 1. Generación de Claves

Cada usuario genera un par de claves:
- **Clave Privada**: Secreta, solo la conoce el usuario
- **Clave Pública**: Se registra en el contrato

```javascript
// Usando el SDK de eERC
const decryptionKey = await eerc.generateDecryptionKey();
const publicKey = curve.generatePublicKey(decryptionKey);
```

### 2. Encriptación de Balances

Los balances se encriptan usando **ElGamal sobre Baby Jubjub**:

```
Balance Real: 1000 tokens
Balance Encriptado: (C1, C2) donde C1 y C2 son puntos en la curva
```

### 3. Suma Homomórfica

Puedes sumar balances encriptados sin desencriptarlos:

```
Enc(A) + Enc(B) = Enc(A + B)
```

Esto permite al contrato actualizar balances sin ver los valores reales.

### 4. Pruebas de Conocimiento Cero

Para transferir, debes generar una prueba ZK que demuestre:
- Conoces tu balance (tienes la clave privada)
- Tienes fondos suficientes
- Los cálculos son correctos

Todo esto **sin revelar** tu balance ni la cantidad transferida.

### 5. Verificación On-Chain

El contrato verifica la prueba ZK y, si es válida, actualiza los balances encriptados.

## Consideraciones de Seguridad

### ⚠️ Importante

Los contratos en este repositorio son **ejemplos educativos simplificados**. Para producción, considera:

1. **Pruebas ZK Reales**
   - Este proyecto usa pruebas ZK simuladas
   - En producción, necesitas circuitos compilados (mint.wasm, transfer.wasm, etc.)
   - Usa el SDK oficial de eERC

2. **Encriptación Real**
   - Los ejemplos usan valores simulados
   - Implementa encriptación real con Baby Jubjub
   - Usa bibliotecas auditadas

3. **Gestión de Claves**
   - Las claves privadas nunca deben estar en el contrato
   - Usa wallets seguros
   - Implementa backup seguro de claves

4. **Auditoría**
   - Audita todos los contratos antes de producción
   - Verifica circuitos ZK
   - Prueba exhaustivamente

5. **Compliance**
   - Implementa KYC/AML según regulación
   - Configura rol de auditor apropiadamente
   - Mantiene logs para compliance

## SDK de eERC

Este proyecto incluye una referencia al SDK oficial:

```
eerc-sdk-reference/
```

### Funciones Principales del SDK

- `generateDecryptionKey()`: Genera clave privada
- `register()`: Registra usuario en el contrato
- `transfer()`: Transferencia encriptada
- `privateMint()`: Mint de tokens
- `decryptPCT()`: Desencripta balance
- `calculateTotalBalance()`: Calcula balance total

### Instalación del SDK

```bash
npm install @avalabs/eerc-sdk
```

### Uso Básico

```javascript
import { EERC } from '@avalabs/eerc-sdk';

const eerc = new EERC(
  publicClient,
  walletClient,
  contractAddress,
  registrarAddress,
  isConverter,
  circuitURLs
);

// Registrar usuario
const { key, transactionHash } = await eerc.register();

// Transferir tokens
const result = await eerc.transfer(
  toAddress,
  amount,
  encryptedBalance,
  decryptedBalance,
  auditorPublicKey
);
```

## Referencias y Recursos

### Documentación Oficial

- **eERC SDK**: https://github.com/ava-labs/eerc-sdk
- **Documentación**: https://avacloud.gitbook.io/encrypted-erc
- **Avalanche Docs**: https://docs.avax.network

### Papers y Especificaciones

- **ElGamal Encryption**: Encriptación homomórfica sobre curvas elípticas
- **Groth16**: Protocolo de pruebas ZK usado
- **Baby Jubjub**: Curva elíptica amigable con ZK

### Herramientas

- **Hardhat**: Framework de desarrollo
- **OpenZeppelin**: Contratos seguros base
- **ethers.js**: Biblioteca de interacción

### Comunidad

- **Avalanche Discord**: https://discord.gg/avalanche
- **Ava Labs GitHub**: https://github.com/ava-labs
- **Developer Forum**: https://forum.avax.network

## Licencia

Este proyecto es de código abierto bajo licencia MIT.

## Contribuciones

Las contribuciones son bienvenidas! Por favor:

1. Fork el repositorio
2. Crea una branch para tu feature
3. Commit tus cambios
4. Push a la branch
5. Abre un Pull Request

## Autor

Proyecto creado para aprender y explorar el estándar eERC20 con enfoque en Real World Assets.

---

**⚠️ Disclaimer**: Este proyecto es solo para fines educativos. Los contratos no han sido auditados y no deben usarse en producción sin una auditoría de seguridad completa.

**🔐 Privacidad**: eERC20 proporciona privacidad transaccional, pero recuerda que la privacidad absoluta en blockchain es compleja. Siempre consulta con expertos legales sobre compliance en tu jurisdicción.

---

**¿Preguntas?** Abre un issue en el repositorio o consulta la documentación oficial de Avalanche.

**Happy Building! 🚀**

