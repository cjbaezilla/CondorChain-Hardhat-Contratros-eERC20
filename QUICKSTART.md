# 🚀 Guía Rápida de Inicio - eERC20 RWA

Esta guía te ayudará a empezar rápidamente con el proyecto eERC20 RWA.

## ⚡ Inicio Rápido (5 minutos)

### 1. Instalar Dependencias

```bash
npm install
```

### 2. Compilar Contratos

```bash
npm run compile
```

### 3. Ejecutar Tests

```bash
npm test
```

### 4. Ver Demostración de Encriptación

```bash
npx hardhat run scripts/interact/encryption-demo.js
```

## 📦 Estructura del Proyecto

```
├── contracts/                 # 11 contratos Solidity
│   ├── BasicEERC20.sol       # ⭐ Empieza aquí
│   ├── AdvancedEERC20.sol
│   ├── EERC20WithMetadata.sol
│   └── rwa/                  # 8 casos de uso RWA
├── scripts/
│   ├── deploy/               # Scripts de despliegue
│   └── interact/             # Scripts de interacción
├── test/                     # Tests unitarios
└── README.md                 # Documentación completa
```

## 🎯 Flujo de Trabajo Recomendado

### Para Aprender

1. **Lee la documentación conceptual**
   ```bash
   # Ver explicación de encriptación
   npx hardhat run scripts/interact/encryption-demo.js
   ```

2. **Estudia BasicEERC20**
   - Abre `contracts/BasicEERC20.sol`
   - Lee los comentarios en español
   - Revisa el test en `test/BasicEERC20.test.js`

3. **Explora casos de uso RWA**
   - Abre contratos en `contracts/rwa/`
   - Cada uno resuelve un problema real
   - Lee el README para entender los beneficios

### Para Desarrollar

1. **Despliega un contrato básico**
   ```bash
   npx hardhat run scripts/deploy/deploy-basic-eerc20.js --network localhost
   ```

2. **Interactúa con el contrato**
   ```bash
   CONTRACT_ADDRESS=0x... npx hardhat run scripts/interact/mint-and-transfer.js --network localhost
   ```

3. **Ejecuta ejemplos de RWA**
   ```bash
   npx hardhat run scripts/interact/rwa-examples.js --network localhost
   ```

## 🌐 Despliegue en Redes

### Red Local

```bash
# Terminal 1: Iniciar nodo local
npx hardhat node

# Terminal 2: Desplegar
npx hardhat run scripts/deploy/deploy-basic-eerc20.js --network localhost
```

### CondorChain

```bash
# Asegúrate de tener PRIVATE_KEY en .env
npm run deploy:condor
```

### Fuji Testnet

```bash
# Obtén AVAX de prueba: https://faucet.avax.network/
npm run deploy:fuji
```

## 📚 Casos de Uso Implementados

| Contrato | Caso de Uso | Privacidad de |
|----------|-------------|---------------|
| `RealEstateEERC20` | Bienes Raíces | Precio, ingresos, valoración |
| `PrivateBondEERC20` | Bonos Corporativos | Tasa de interés, cupones |
| `PrivateInvoiceEERC20` | Factoring | Deudor, monto, descuento |
| `CommodityEERC20` | Commodities | Volumen, precio, costos |
| `CarbonCreditEERC20` | Créditos de Carbono | Huella, volumen |
| `PrivateFundEERC20` | Fondos de Inversión | NAV, holdings, retornos |
| `EquipmentCollateralEERC20` | Equipamiento | Valor, condición, términos |
| `IPEERC20` | Propiedad Intelectual | Regalías, términos |

## 🔑 Conceptos Clave

### 1. Registro de Usuario

```javascript
// Cada usuario registra su clave pública
await token.registerPublicKey(publicKeyX, publicKeyY);
```

### 2. Balance Encriptado

```javascript
// Balance visible pero encriptado
const balance = await token.getEncryptedBalance(user);
// { c1x, c1y, c2x, c2y } - Solo el usuario puede desencriptar
```

### 3. Transferencia Privada

```javascript
// Transferir sin revelar el monto
await token.transferEncrypted(
  to,
  newSenderBalance,  // Nuevo balance encriptado
  receiverAmount,    // Cantidad encriptada
  proof              // Prueba ZK
);
```

## ⚠️ Importante

Estos contratos son **ejemplos educativos**:
- ✅ Perfectos para aprender el concepto
- ✅ Demuestran casos de uso reales
- ❌ NO usar en producción sin auditoría
- ❌ NO incluyen pruebas ZK reales
- ❌ NO incluyen encriptación real

## 🔧 Comandos Útiles

```bash
# Compilar
npm run compile

# Tests
npm test

# Limpiar
npx hardhat clean

# Ver ayuda
npx hardhat help

# Ver cuentas de prueba
npx hardhat accounts

# Consola interactiva
npx hardhat console --network localhost
```

## 📖 Próximos Pasos

1. **Lee el README completo** - Documentación detallada
2. **Explora el SDK** - `eerc-sdk-reference/`
3. **Estudia los tests** - Aprende los patrones
4. **Experimenta** - Modifica y prueba
5. **Contribuye** - Abre PRs con mejoras

## 🆘 Solución de Problemas

### Error: Cannot find module

```bash
npm install
```

### Error: Invalid nonce

```bash
# Reinicia el nodo local o cambia de cuenta
```

### Compilación falla

```bash
npx hardhat clean
npm run compile
```

## 📞 Soporte

- **Documentación completa**: Ver `README.md`
- **SDK oficial**: https://github.com/ava-labs/eerc-sdk
- **Avalanche Docs**: https://docs.avax.network
- **Issues**: Abre un issue en el repositorio

## 🎓 Recursos de Aprendizaje

### Orden Sugerido

1. `encryption-demo.js` - Conceptos básicos
2. `BasicEERC20.sol` - Implementación simple
3. `BasicEERC20.test.js` - Cómo usar el contrato
4. `rwa-examples.js` - Casos de uso reales
5. `README.md` - Documentación completa

### Tiempo Estimado

- ⚡ Quickstart: **15 minutos**
- 📚 Entender conceptos: **1 hora**
- 🔨 Primera implementación: **2-3 horas**
- 🎯 Dominar RWA patterns: **1 día**

---

**¿Listo para empezar?** 

```bash
npm install && npm run compile && npm test
```

**¡Happy Coding! 🚀**

