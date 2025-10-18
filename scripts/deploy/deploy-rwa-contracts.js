const hre = require("hardhat");

async function main() {
  console.log("🚀 Desplegando todos los contratos RWA...\n");

  const [deployer] = await hre.ethers.getSigners();
  console.log("Desplegando con la cuenta:", deployer.address);

  const balance = await hre.ethers.provider.getBalance(deployer.address);
  console.log("Balance de la cuenta:", hre.ethers.formatEther(balance), "ETH\n");

  const deployedContracts = {};

  // 1. RealEstateEERC20
  console.log("1️⃣ Desplegando RealEstateEERC20...");
  const RealEstateEERC20 = await hre.ethers.getContractFactory("RealEstateEERC20");
  const realEstate = await RealEstateEERC20.deploy(
    "Real Estate Token",
    "REET",
    "123 Main Street, Santiago",
    "Residential",
    100 // 100 tokens = 100% del inmueble
  );
  await realEstate.waitForDeployment();
  deployedContracts.realEstate = await realEstate.getAddress();
  console.log("✅ RealEstateEERC20:", deployedContracts.realEstate, "\n");

  // 2. PrivateBondEERC20
  console.log("2️⃣ Desplegando PrivateBondEERC20...");
  const PrivateBondEERC20 = await hre.ethers.getContractFactory("PrivateBondEERC20");
  const maturityDate = Math.floor(Date.now() / 1000) + (365 * 24 * 60 * 60); // 1 año
  const bond = await PrivateBondEERC20.deploy(
    "Corporate Bond Token",
    "CBND",
    "Acme Corporation",
    "Senior Secured",
    1000000, // 1M tokens
    maturityDate,
    90 // Cupones cada 90 días
  );
  await bond.waitForDeployment();
  deployedContracts.bond = await bond.getAddress();
  console.log("✅ PrivateBondEERC20:", deployedContracts.bond, "\n");

  // 3. PrivateInvoiceEERC20
  console.log("3️⃣ Desplegando PrivateInvoiceEERC20...");
  const PrivateInvoiceEERC20 = await hre.ethers.getContractFactory("PrivateInvoiceEERC20");
  const dueDate = Math.floor(Date.now() / 1000) + (60 * 24 * 60 * 60); // 60 días
  const invoice = await PrivateInvoiceEERC20.deploy(
    "Invoice Token",
    "INVT",
    "INV-2024-001",
    "Technology",
    dueDate,
    deployer.address
  );
  await invoice.waitForDeployment();
  deployedContracts.invoice = await invoice.getAddress();
  console.log("✅ PrivateInvoiceEERC20:", deployedContracts.invoice, "\n");

  // 4. CommodityEERC20
  console.log("4️⃣ Desplegando CommodityEERC20...");
  const CommodityEERC20 = await hre.ethers.getContractFactory("CommodityEERC20");
  const commodity = await CommodityEERC20.deploy(
    "Gold Token",
    "XAUT",
    "Gold",
    "troy oz",
    "Vault 47, Zurich"
  );
  await commodity.waitForDeployment();
  deployedContracts.commodity = await commodity.getAddress();
  console.log("✅ CommodityEERC20:", deployedContracts.commodity, "\n");

  // 5. CarbonCreditEERC20
  console.log("5️⃣ Desplegando CarbonCreditEERC20...");
  const CarbonCreditEERC20 = await hre.ethers.getContractFactory("CarbonCreditEERC20");
  const carbon = await CarbonCreditEERC20.deploy(
    "Carbon Credit Token",
    "CCT",
    "PROJ-FOREST-2024",
    "Forestry",
    "VCS",
    2024
  );
  await carbon.waitForDeployment();
  deployedContracts.carbon = await carbon.getAddress();
  console.log("✅ CarbonCreditEERC20:", deployedContracts.carbon, "\n");

  // 6. PrivateFundEERC20
  console.log("6️⃣ Desplegando PrivateFundEERC20...");
  const PrivateFundEERC20 = await hre.ethers.getContractFactory("PrivateFundEERC20");
  const fund = await PrivateFundEERC20.deploy(
    "Private Fund Token",
    "PFT",
    "Tech Ventures Fund I",
    "Venture Capital",
    "Early Stage Tech",
    deployer.address,
    200 // 2% management fee
  );
  await fund.waitForDeployment();
  deployedContracts.fund = await fund.getAddress();
  console.log("✅ PrivateFundEERC20:", deployedContracts.fund, "\n");

  // 7. EquipmentCollateralEERC20
  console.log("7️⃣ Desplegando EquipmentCollateralEERC20...");
  const EquipmentCollateralEERC20 = await hre.ethers.getContractFactory("EquipmentCollateralEERC20");
  const equipment = await EquipmentCollateralEERC20.deploy(
    "Equipment Token",
    "EQPT",
    "Industrial Machinery",
    "Caterpillar",
    "2023"
  );
  await equipment.waitForDeployment();
  deployedContracts.equipment = await equipment.getAddress();
  console.log("✅ EquipmentCollateralEERC20:", deployedContracts.equipment, "\n");

  // 8. IPEERC20
  console.log("8️⃣ Desplegando IPEERC20...");
  const IPEERC20 = await hre.ethers.getContractFactory("IPEERC20");
  const expirationDate = Math.floor(Date.now() / 1000) + (20 * 365 * 24 * 60 * 60); // 20 años
  const ip = await IPEERC20.deploy(
    "IP Token",
    "IPT",
    "Patent",
    "US-2024-123456",
    "United States",
    deployer.address,
    expirationDate
  );
  await ip.waitForDeployment();
  deployedContracts.ip = await ip.getAddress();
  console.log("✅ IPEERC20:", deployedContracts.ip, "\n");

  // Resumen
  console.log("\n" + "=".repeat(70));
  console.log("📋 RESUMEN DE DESPLIEGUE");
  console.log("=".repeat(70));
  console.log("\n✨ Todos los contratos RWA han sido desplegados exitosamente!\n");
  
  console.log("Direcciones de los contratos:");
  console.log("-".repeat(70));
  Object.entries(deployedContracts).forEach(([name, address]) => {
    console.log(`${name.padEnd(20)}: ${address}`);
  });
  console.log("-".repeat(70));
  
  console.log("\n💾 Guarda estas direcciones para interactuar con los contratos");
  
  // Guardar direcciones en archivo JSON
  const fs = require("fs");
  const path = require("path");
  
  const deploymentData = {
    network: hre.network.name,
    deployer: deployer.address,
    timestamp: new Date().toISOString(),
    contracts: deployedContracts
  };
  
  const deploymentsDir = path.join(__dirname, "..", "..", "deployments");
  if (!fs.existsSync(deploymentsDir)) {
    fs.mkdirSync(deploymentsDir, { recursive: true });
  }
  
  const filename = `rwa-contracts-${hre.network.name}-${Date.now()}.json`;
  const filepath = path.join(deploymentsDir, filename);
  
  fs.writeFileSync(filepath, JSON.stringify(deploymentData, null, 2));
  console.log(`\n📄 Direcciones guardadas en: ${filepath}`);
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error("❌ Error durante el despliegue:", error);
    process.exit(1);
  });

