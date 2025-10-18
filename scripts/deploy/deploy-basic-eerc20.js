const hre = require("hardhat");

async function main() {
  console.log("🚀 Desplegando BasicEERC20...\n");

  const [deployer] = await hre.ethers.getSigners();
  console.log("Desplegando con la cuenta:", deployer.address);

  const balance = await hre.ethers.provider.getBalance(deployer.address);
  console.log("Balance de la cuenta:", hre.ethers.formatEther(balance), "ETH\n");

  // Parámetros del contrato
  const name = "Basic Encrypted Token";
  const symbol = "BEETK";
  const decimals = 2;

  console.log("Parámetros:");
  console.log("- Nombre:", name);
  console.log("- Símbolo:", symbol);
  console.log("- Decimales:", decimals, "\n");

  // Desplegar contrato
  const BasicEERC20 = await hre.ethers.getContractFactory("BasicEERC20");
  const token = await BasicEERC20.deploy(name, symbol, decimals);

  await token.waitForDeployment();

  const address = await token.getAddress();
  console.log("✅ BasicEERC20 desplegado en:", address);
  console.log("\n📝 Guarda esta dirección para interactuar con el contrato\n");

  // Verificar información del contrato
  console.log("Verificando información del contrato...");
  console.log("- Nombre:", await token.name());
  console.log("- Símbolo:", await token.symbol());
  console.log("- Decimales:", await token.decimals());
  console.log("- Owner:", await token.owner());
  
  console.log("\n✨ Despliegue completado exitosamente!");
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error("❌ Error durante el despliegue:", error);
    process.exit(1);
  });

