const hre = require("hardhat");

async function main() {
  console.log("🚀 Desplegando en CondorChain...\n");

  // Verificar que estamos en la red correcta
  const network = hre.network.name;
  if (network !== "condorchain") {
    console.error("❌ Error: Este script debe ejecutarse en la red 'condorchain'");
    console.log("Usa: npx hardhat run scripts/deploy/deploy-to-condor.js --network condorchain");
    process.exit(1);
  }

  const [deployer] = await hre.ethers.getSigners();
  console.log("Desplegando con la cuenta:", deployer.address);

  const balance = await hre.ethers.provider.getBalance(deployer.address);
  console.log("Balance de la cuenta:", hre.ethers.formatEther(balance), "ETH\n");

  if (balance === 0n) {
    console.error("❌ Error: La cuenta no tiene balance");
    console.log("Por favor, fondea la cuenta antes de desplegar");
    process.exit(1);
  }

  // Desplegar contrato de ejemplo - BasicEERC20
  console.log("Desplegando BasicEERC20...");
  const BasicEERC20 = await hre.ethers.getContractFactory("BasicEERC20");
  const token = await BasicEERC20.deploy(
    "Condor Encrypted Token",
    "CEET",
    2
  );

  await token.waitForDeployment();
  const address = await token.getAddress();
  
  console.log("\n✅ BasicEERC20 desplegado en CondorChain!");
  console.log("Dirección del contrato:", address);
  console.log("\nPuedes verificar el contrato en el explorador de bloques de CondorChain");
  console.log("\n💡 Para desplegar los contratos RWA, ejecuta:");
  console.log("npx hardhat run scripts/deploy/deploy-rwa-contracts.js --network condorchain");
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error("❌ Error durante el despliegue:", error);
    process.exit(1);
  });

