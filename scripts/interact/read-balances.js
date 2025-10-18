const hre = require("hardhat");

/**
 * Script para leer balances encriptados de múltiples usuarios
 */

async function main() {
  console.log("🔍 Consulta de Balances Encriptados\n");

  const CONTRACT_ADDRESS = process.env.CONTRACT_ADDRESS || "0x...";
  
  if (CONTRACT_ADDRESS === "0x...") {
    console.error("❌ Error: Por favor, establece CONTRACT_ADDRESS");
    console.log("Usa: CONTRACT_ADDRESS=0x... npx hardhat run scripts/interact/read-balances.js");
    process.exit(1);
  }

  console.log("Conectando al contrato:", CONTRACT_ADDRESS, "\n");
  const BasicEERC20 = await hre.ethers.getContractFactory("BasicEERC20");
  const token = BasicEERC20.attach(CONTRACT_ADDRESS);

  // Obtener cuentas
  const accounts = await hre.ethers.getSigners();
  
  console.log("Información del contrato:");
  console.log("- Nombre:", await token.name());
  console.log("- Símbolo:", await token.symbol());
  console.log("- Decimales:", await token.decimals());
  console.log("- Owner:", await token.owner());
  console.log("\n" + "=".repeat(80) + "\n");

  // Consultar balance para cada cuenta
  console.log("Consultando balances encriptados...\n");
  
  for (let i = 0; i < Math.min(accounts.length, 5); i++) {
    const account = accounts[i];
    
    try {
      // Verificar si está registrado
      const isRegistered = await token.isUserRegistered(account.address);
      
      console.log(`Cuenta ${i + 1}: ${account.address}`);
      console.log(`Registrado: ${isRegistered ? "✅ Sí" : "❌ No"}`);
      
      if (isRegistered) {
        // Obtener clave pública
        const pubKey = await token.getPublicKey(account.address);
        console.log(`Clave Pública: (${pubKey.x.toString()}, ${pubKey.y.toString()})`);
        
        // Obtener balance encriptado
        const balance = await token.getEncryptedBalance(account.address);
        
        console.log("Balance Encriptado:");
        console.log(`  C1: (${balance.c1x.toString()}, ${balance.c1y.toString()})`);
        console.log(`  C2: (${balance.c2x.toString()}, ${balance.c2y.toString()})`);
        
        // Verificar si tiene balance (todos los componentes son 0)
        const hasBalance = balance.c1x !== 0n || balance.c1y !== 0n || 
                          balance.c2x !== 0n || balance.c2y !== 0n;
        console.log(`Tiene balance: ${hasBalance ? "✅ Sí" : "❌ No"}`);
      }
      
      console.log("-".repeat(80) + "\n");
    } catch (error) {
      console.error(`Error consultando cuenta ${i + 1}:`, error.message, "\n");
    }
  }

  console.log("💡 Recuerda:");
  console.log("- Los balances están encriptados usando criptografía de curva elíptica");
  console.log("- Solo el propietario de la clave privada puede desencriptar su balance");
  console.log("- Para desencriptar, necesitas usar el SDK de eERC con tu clave privada");
  console.log("\n📚 Más información: https://github.com/ava-labs/eerc-sdk");
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });

