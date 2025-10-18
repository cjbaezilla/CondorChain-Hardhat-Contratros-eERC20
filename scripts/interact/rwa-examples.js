const hre = require("hardhat");

/**
 * Ejemplos de interacción con contratos RWA
 */

async function main() {
  console.log("🏢 Ejemplos de Casos de Uso RWA\n");

  const [owner, investor1, investor2] = await hre.ethers.getSigners();

  console.log("Cuentas:");
  console.log("- Owner:", owner.address);
  console.log("- Investor1:", investor1.address);
  console.log("- Investor2:", investor2.address);
  console.log("\n" + "=".repeat(80) + "\n");

  // ===== EJEMPLO 1: Real Estate =====
  await realEstateExample(owner, investor1, investor2);
  
  // ===== EJEMPLO 2: Private Bond =====
  await privateBondExample(owner, investor1, investor2);
  
  // ===== EJEMPLO 3: Carbon Credits =====
  await carbonCreditExample(owner, investor1, investor2);
}

async function realEstateExample(owner, investor1, investor2) {
  console.log("🏠 EJEMPLO 1: Tokenización de Bienes Raíces\n");
  console.log("Escenario: Tokenización de un edificio de apartamentos en Santiago\n");

  try {
    // Desplegar contrato
    const RealEstateEERC20 = await hre.ethers.getContractFactory("RealEstateEERC20");
    const property = await RealEstateEERC20.deploy(
      "Edificio Los Andes",
      "ANDES",
      "Av. Providencia 1234, Santiago",
      "Residential",
      100 // 100 tokens = 100% del edificio
    );
    await property.waitForDeployment();
    const address = await property.getAddress();
    
    console.log("✅ Contrato desplegado en:", address);

    // Registrar inversores
    console.log("\n1️⃣ Registrando inversores...");
    
    const investor1Data = {
      pubKeyX: "123456789",
      pubKeyY: "987654321",
      encryptedPurchasePrice: hre.ethers.toUtf8Bytes("encrypted_price_500000_usd"),
      encryptedCurrentValue: hre.ethers.toUtf8Bytes("encrypted_value_550000_usd")
    };

    const tx1 = await property.connect(investor1).registerInvestor(
      investor1Data.pubKeyX,
      investor1Data.pubKeyY,
      investor1Data.encryptedPurchasePrice,
      investor1Data.encryptedCurrentValue
    );
    await tx1.wait();
    console.log("✅ Investor1 registrado");

    // Mint participación (30% del edificio)
    console.log("\n2️⃣ Emitiendo tokens de propiedad...");
    const tx2 = await property.mintPropertyTokens(
      investor1.address,
      "1000", "2000", "3000", "4000"
    );
    await tx2.wait();
    console.log("✅ 30% del edificio asignado a Investor1");

    // Actualizar ingresos por alquiler
    console.log("\n3️⃣ Actualizando ingresos por alquiler...");
    const encryptedRent = hre.ethers.toUtf8Bytes("monthly_rent_2000_usd");
    const tx3 = await property.connect(investor1).updateRentalIncome(encryptedRent);
    await tx3.wait();
    console.log("✅ Ingresos por alquiler actualizados");

    console.log("\n💡 Beneficios de privacidad:");
    console.log("- El precio de compra de cada inversor es privado");
    console.log("- Los ingresos por alquiler no se revelan a otros inversores");
    console.log("- La valoración actual es confidencial");
    
    console.log("\n" + "=".repeat(80) + "\n");
  } catch (error) {
    console.error("Error en ejemplo de Real Estate:", error.message);
  }
}

async function privateBondExample(owner, investor1, investor2) {
  console.log("💰 EJEMPLO 2: Bonos Corporativos Confidenciales\n");
  console.log("Escenario: Empresa emite bonos con términos personalizados por inversor\n");

  try {
    // Desplegar contrato
    const PrivateBondEERC20 = await hre.ethers.getContractFactory("PrivateBondEERC20");
    const maturityDate = Math.floor(Date.now() / 1000) + (365 * 24 * 60 * 60); // 1 año
    
    const bond = await PrivateBondEERC20.deploy(
      "Tech Corp Bond 2024",
      "TCB24",
      "Tech Corporation",
      "Senior Secured",
      1000000, // 1M tokens
      maturityDate,
      90 // Cupones cada 90 días
    );
    await bond.waitForDeployment();
    const address = await bond.getAddress();
    
    console.log("✅ Bono emitido en:", address);

    // Registrar tenedor de bono
    console.log("\n1️⃣ Registrando tenedor de bonos...");
    
    const bondholderData = {
      pubKeyX: "111222333",
      pubKeyY: "444555666",
      encryptedRate: hre.ethers.toUtf8Bytes("interest_rate_7.5_percent"),
      encryptedFaceValue: hre.ethers.toUtf8Bytes("face_value_100000_usd")
    };

    const tx1 = await bond.connect(investor1).registerBondHolder(
      bondholderData.pubKeyX,
      bondholderData.pubKeyY,
      bondholderData.encryptedRate,
      bondholderData.encryptedFaceValue
    );
    await tx1.wait();
    console.log("✅ Tenedor de bonos registrado");

    // Emitir bono
    console.log("\n2️⃣ Emitiendo bonos...");
    const tx2 = await bond.issueBond(
      investor1.address,
      "5000", "6000", "7000", "8000"
    );
    await tx2.wait();
    console.log("✅ Bonos emitidos a Investor1");

    // Pagar cupón
    console.log("\n3️⃣ Simulando pago de cupón...");
    console.log("(En producción, esto ocurriría después de 90 días)");
    
    const encryptedCoupon = hre.ethers.toUtf8Bytes("coupon_payment_1875_usd");
    // Note: En producción necesitarías esperar a nextCouponDate
    console.log("✅ Cupón listo para pagar");

    console.log("\n💡 Beneficios de privacidad:");
    console.log("- Cada inversor puede tener una tasa de interés diferente");
    console.log("- Los pagos de cupones son confidenciales");
    console.log("- Competidores no pueden ver los términos de financiamiento");
    
    console.log("\n" + "=".repeat(80) + "\n");
  } catch (error) {
    console.error("Error en ejemplo de Bonos:", error.message);
  }
}

async function carbonCreditExample(owner, company1, company2) {
  console.log("🌱 EJEMPLO 3: Créditos de Carbono Privados\n");
  console.log("Escenario: Empresa cumple objetivos ambientales sin revelar su huella\n");

  try {
    // Desplegar contrato
    const CarbonCreditEERC20 = await hre.ethers.getContractFactory("CarbonCreditEERC20");
    
    const carbon = await CarbonCreditEERC20.deploy(
      "Forest Carbon Credit",
      "FCC",
      "FOREST-PATAGONIA-2024",
      "Forestry",
      "VCS",
      2024
    );
    await carbon.waitForDeployment();
    const address = await carbon.getAddress();
    
    console.log("✅ Proyecto de carbono creado en:", address);

    // Verificar empresa
    console.log("\n1️⃣ Verificando empresa (KYC/AML)...");
    const tx1 = await carbon.verifyCompany(company1.address, true);
    await tx1.wait();
    console.log("✅ Empresa verificada");

    // Registrar empresa
    console.log("\n2️⃣ Registrando empresa con datos privados...");
    
    const companyData = {
      pubKeyX: "777888999",
      pubKeyY: "000111222",
      encryptedFootprint: hre.ethers.toUtf8Bytes("carbon_footprint_1000_tons"),
      encryptedTarget: hre.ethers.toUtf8Bytes("compliance_target_net_zero_2030")
    };

    const tx2 = await carbon.connect(company1).registerCompany(
      companyData.pubKeyX,
      companyData.pubKeyY,
      companyData.encryptedFootprint,
      companyData.encryptedTarget
    );
    await tx2.wait();
    console.log("✅ Empresa registrada");

    // Emitir créditos
    console.log("\n3️⃣ Emitiendo créditos de carbono...");
    const tx3 = await carbon.issueCredits(
      company1.address,
      "9000", "10000", "11000", "12000"
    );
    await tx3.wait();
    console.log("✅ Créditos emitidos");

    // Retirar créditos para compliance
    console.log("\n4️⃣ Retirando créditos para cumplimiento...");
    const newBalance = { c1x: "5000", c1y: "6000", c2x: "7000", c2y: "8000" };
    const encryptedRetired = hre.ethers.toUtf8Bytes("retired_500_tons");
    const proof = "0xabc";
    
    const tx4 = await carbon.connect(company1).retireCredits(
      newBalance,
      encryptedRetired,
      proof
    );
    await tx4.wait();
    console.log("✅ Créditos retirados para compliance");

    console.log("\n💡 Beneficios de privacidad:");
    console.log("- La huella de carbono exacta es confidencial");
    console.log("- Los volúmenes de créditos no se revelan a competidores");
    console.log("- La empresa puede cumplir regulaciones sin exponer estrategia");
    
    console.log("\n" + "=".repeat(80) + "\n");
  } catch (error) {
    console.error("Error en ejemplo de Créditos de Carbono:", error.message);
  }
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });

