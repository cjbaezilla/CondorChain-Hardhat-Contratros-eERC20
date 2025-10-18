const hre = require("hardhat");

async function main() {
  console.log("🚀 Desplegando en Fuji Testnet...\n");

  // Verificar que estamos en la red correcta
  const network = hre.network.name;
  if (network !== "fuji") {
    console.error("❌ Error: Este script debe ejecutarse en la red 'fuji'");
    console.log("Usa: npx hardhat run scripts/deploy/deploy-to-fuji.js --network fuji");
    process.exit(1);
  }

  const [deployer] = await hre.ethers.getSigners();
  console.log("Desplegando con la cuenta:", deployer.address);

  const balance = await hre.ethers.provider.getBalance(deployer.address);
  console.log("Balance de la cuenta:", hre.ethers.formatEther(balance), "AVAX\n");

  if (balance === 0n) {
    console.error("❌ Error: La cuenta no tiene balance");
    console.log("Obtén AVAX de prueba del faucet: https://faucet.avax.network/");
    process.exit(1);
  }

  // Desplegar contrato de ejemplo - BasicEERC20
  console.log("Desplegando BasicEERC20...");
  const BasicEERC20 = await hre.ethers.getContractFactory("BasicEERC20");
  const token = await BasicEERC20.deploy(
    "Fuji Encrypted Token",
    "FEET",
    2
  );

  await token.waitForDeployment();
  const address = await token.getAddress();
  
  console.log("\n✅ BasicEERC20 desplegado en Fuji Testnet!");
  console.log("Dirección del contrato:", address);
  console.log("\nPuedes verificar el contrato en:");
  console.log(`https://testnet.snowtrace.io/address/${address}`);
  
  console.log("\n💡 Para verificar el contrato, ejecuta:");
  console.log(`npx hardhat verify --network fuji ${address} "Fuji Encrypted Token" "FEET" 2`);
  
  console.log("\n💡 Para desplegar los contratos RWA, ejecuta:");
  console.log("npx hardhat run scripts/deploy/deploy-rwa-contracts.js --network fuji");
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error("❌ Error durante el despliegue:", error);
    process.exit(1);
  });

