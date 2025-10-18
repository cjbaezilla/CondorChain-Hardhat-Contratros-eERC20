const hre = require("hardhat");

/**
 * Script de ejemplo para mint y transferencia de tokens encriptados
 * Nota: Este es un ejemplo simplificado. En producción, necesitarías:
 * - Generar claves públicas/privadas reales usando el SDK de eERC
 * - Crear pruebas ZK válidas
 * - Encriptar balances correctamente
 */

async function main() {
  console.log("🔐 Ejemplo de Mint y Transferencia Encriptada\n");

  const [owner, user1, user2] = await hre.ethers.getSigners();
  
  // Dirección del contrato desplegado (reemplaza con tu dirección)
  const CONTRACT_ADDRESS = process.env.CONTRACT_ADDRESS || "0x...";
  
  if (CONTRACT_ADDRESS === "0x...") {
    console.error("❌ Error: Por favor, establece CONTRACT_ADDRESS");
    console.log("Usa: CONTRACT_ADDRESS=0x... npx hardhat run scripts/interact/mint-and-transfer.js");
    process.exit(1);
  }

  console.log("Conectando al contrato:", CONTRACT_ADDRESS);
  const BasicEERC20 = await hre.ethers.getContractFactory("BasicEERC20");
  const token = BasicEERC20.attach(CONTRACT_ADDRESS);

  console.log("\nInformación del token:");
  console.log("- Nombre:", await token.name());
  console.log("- Símbolo:", await token.symbol());
  console.log("- Decimales:", await token.decimals());

  // Paso 1: Registrar usuarios con claves públicas simuladas
  console.log("\n📝 Paso 1: Registrando usuarios...");
  
  // Claves públicas simuladas (en producción, estas vendrían del SDK)
  const user1PubKey = {
    x: "123456789012345678901234567890",
    y: "987654321098765432109876543210"
  };
  
  const user2PubKey = {
    x: "111222333444555666777888999000",
    y: "000999888777666555444333222111"
  };

  try {
    const isUser1Registered = await token.isUserRegistered(user1.address);
    if (!isUser1Registered) {
      console.log("Registrando User1...");
      const tx1 = await token.connect(user1).registerPublicKey(
        user1PubKey.x,
        user1PubKey.y
      );
      await tx1.wait();
      console.log("✅ User1 registrado");
    } else {
      console.log("User1 ya está registrado");
    }

    const isUser2Registered = await token.isUserRegistered(user2.address);
    if (!isUser2Registered) {
      console.log("Registrando User2...");
      const tx2 = await token.connect(user2).registerPublicKey(
        user2PubKey.x,
        user2PubKey.y
      );
      await tx2.wait();
      console.log("✅ User2 registrado");
    } else {
      console.log("User2 ya está registrado");
    }
  } catch (error) {
    console.error("Error registrando usuarios:", error.message);
  }

  // Paso 2: Mint tokens para User1
  console.log("\n💰 Paso 2: Haciendo mint de tokens para User1...");
  
  // Balance encriptado simulado
  const encryptedBalance = {
    c1x: "100000000000000000000",
    c1y: "200000000000000000000",
    c2x: "300000000000000000000",
    c2y: "400000000000000000000"
  };

  try {
    const tx3 = await token.mintEncrypted(
      user1.address,
      encryptedBalance.c1x,
      encryptedBalance.c1y,
      encryptedBalance.c2x,
      encryptedBalance.c2y
    );
    await tx3.wait();
    console.log("✅ Tokens minteados para User1");
    console.log("TX Hash:", tx3.hash);
  } catch (error) {
    console.error("Error haciendo mint:", error.message);
  }

  // Paso 3: Ver balance encriptado de User1
  console.log("\n🔍 Paso 3: Consultando balance encriptado de User1...");
  try {
    const balance = await token.getEncryptedBalance(user1.address);
    console.log("Balance encriptado de User1:");
    console.log("- C1x:", balance.c1x.toString());
    console.log("- C1y:", balance.c1y.toString());
    console.log("- C2x:", balance.c2x.toString());
    console.log("- C2y:", balance.c2y.toString());
    console.log("\n💡 En producción, solo User1 podría desencriptar este balance");
  } catch (error) {
    console.error("Error consultando balance:", error.message);
  }

  // Paso 4: Transferencia encriptada de User1 a User2
  console.log("\n💸 Paso 4: Transferencia encriptada de User1 a User2...");
  
  // En producción, estos valores vendrían de:
  // 1. Desencriptar el balance actual
  // 2. Calcular nuevo balance (balance - cantidad)
  // 3. Encriptar la cantidad para el receptor
  // 4. Generar prueba ZK
  
  const newSenderBalance = {
    c1x: "50000000000000000000",
    c1y: "60000000000000000000",
    c2x: "70000000000000000000",
    c2y: "80000000000000000000"
  };

  const receiverAmount = {
    c1x: "90000000000000000000",
    c1y: "100000000000000000000",
    c2x: "110000000000000000000",
    c2y: "120000000000000000000"
  };

  const proof = "0x1234"; // Prueba ZK simulada

  try {
    const tx4 = await token.connect(user1).transferEncrypted(
      user2.address,
      newSenderBalance,
      receiverAmount,
      proof
    );
    await tx4.wait();
    console.log("✅ Transferencia completada");
    console.log("TX Hash:", tx4.hash);
  } catch (error) {
    console.error("Error en transferencia:", error.message);
  }

  // Paso 5: Verificar balances finales
  console.log("\n🔍 Paso 5: Verificando balances finales...");
  try {
    const balanceUser1 = await token.getEncryptedBalance(user1.address);
    const balanceUser2 = await token.getEncryptedBalance(user2.address);
    
    console.log("\nBalance encriptado final de User1:");
    console.log("- C1x:", balanceUser1.c1x.toString());
    
    console.log("\nBalance encriptado final de User2:");
    console.log("- C1x:", balanceUser2.c1x.toString());
    
    console.log("\n✅ Proceso completado exitosamente!");
    console.log("\n💡 Notas importantes:");
    console.log("- Los balances mostrados están encriptados");
    console.log("- En producción, necesitarías el SDK de eERC para desencriptar");
    console.log("- Las pruebas ZK reales requieren circuitos ZK compilados");
  } catch (error) {
    console.error("Error consultando balances:", error.message);
  }
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });

