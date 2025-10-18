const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("BasicEERC20", function () {
  let token;
  let owner;
  let user1;
  let user2;

  beforeEach(async function () {
    [owner, user1, user2] = await ethers.getSigners();

    const BasicEERC20 = await ethers.getContractFactory("BasicEERC20");
    token = await BasicEERC20.deploy("Test Encrypted Token", "TEST", 2);
    await token.waitForDeployment();
  });

  describe("Deployment", function () {
    it("Should set the right token name", async function () {
      expect(await token.name()).to.equal("Test Encrypted Token");
    });

    it("Should set the right token symbol", async function () {
      expect(await token.symbol()).to.equal("TEST");
    });

    it("Should set the right decimals", async function () {
      expect(await token.decimals()).to.equal(2);
    });

    it("Should set the deployer as owner", async function () {
      expect(await token.owner()).to.equal(owner.address);
    });
  });

  describe("User Registration", function () {
    it("Should register a user with public key", async function () {
      const pubKeyX = "123456789";
      const pubKeyY = "987654321";

      await expect(token.connect(user1).registerPublicKey(pubKeyX, pubKeyY))
        .to.emit(token, "UserRegistered")
        .withArgs(user1.address, pubKeyX, pubKeyY);

      const isRegistered = await token.isUserRegistered(user1.address);
      expect(isRegistered).to.be.true;
    });

    it("Should not allow registering with zero public key", async function () {
      await expect(
        token.connect(user1).registerPublicKey(0, 0)
      ).to.be.revertedWith("Invalid public key");
    });

    it("Should not allow registering twice", async function () {
      const pubKeyX = "123456789";
      const pubKeyY = "987654321";

      await token.connect(user1).registerPublicKey(pubKeyX, pubKeyY);

      await expect(
        token.connect(user1).registerPublicKey(pubKeyX, pubKeyY)
      ).to.be.revertedWith("User already registered");
    });

    it("Should store and retrieve public key", async function () {
      const pubKeyX = "123456789";
      const pubKeyY = "987654321";

      await token.connect(user1).registerPublicKey(pubKeyX, pubKeyY);

      const pubKey = await token.getPublicKey(user1.address);
      expect(pubKey.x).to.equal(pubKeyX);
      expect(pubKey.y).to.equal(pubKeyY);
    });
  });

  describe("Minting", function () {
    beforeEach(async function () {
      // Register user1
      await token.connect(user1).registerPublicKey("123456789", "987654321");
    });

    it("Should allow owner to mint encrypted tokens", async function () {
      const c1x = "100";
      const c1y = "200";
      const c2x = "300";
      const c2y = "400";

      await expect(token.mintEncrypted(user1.address, c1x, c1y, c2x, c2y))
        .to.emit(token, "EncryptedMint");

      const balance = await token.getEncryptedBalance(user1.address);
      expect(balance.c1x).to.equal(c1x);
      expect(balance.c1y).to.equal(c1y);
      expect(balance.c2x).to.equal(c2x);
      expect(balance.c2y).to.equal(c2y);
    });

    it("Should not allow non-owner to mint", async function () {
      await expect(
        token.connect(user1).mintEncrypted(user1.address, "100", "200", "300", "400")
      ).to.be.revertedWithCustomError(token, "OwnableUnauthorizedAccount");
    });

    it("Should not mint to unregistered user", async function () {
      await expect(
        token.mintEncrypted(user2.address, "100", "200", "300", "400")
      ).to.be.revertedWith("User not registered");
    });
  });

  describe("Transfers", function () {
    beforeEach(async function () {
      // Register both users
      await token.connect(user1).registerPublicKey("111", "222");
      await token.connect(user2).registerPublicKey("333", "444");

      // Mint tokens to user1
      await token.mintEncrypted(user1.address, "1000", "2000", "3000", "4000");
    });

    it("Should allow encrypted transfer", async function () {
      const newSenderBalance = {
        c1x: "500",
        c1y: "600",
        c2x: "700",
        c2y: "800"
      };

      const receiverAmount = {
        c1x: "900",
        c1y: "1000",
        c2x: "1100",
        c2y: "1200"
      };

      const proof = "0x1234";

      await expect(
        token.connect(user1).transferEncrypted(
          user2.address,
          newSenderBalance,
          receiverAmount,
          proof
        )
      ).to.emit(token, "EncryptedTransfer");

      // Check sender balance updated
      const senderBalance = await token.getEncryptedBalance(user1.address);
      expect(senderBalance.c1x).to.equal(newSenderBalance.c1x);

      // Check receiver balance updated
      const receiverBalance = await token.getEncryptedBalance(user2.address);
      expect(receiverBalance.c1x).to.equal(receiverAmount.c1x);
    });

    it("Should not transfer to unregistered user", async function () {
      const newSenderBalance = { c1x: "500", c1y: "600", c2x: "700", c2y: "800" };
      const receiverAmount = { c1x: "900", c1y: "1000", c2x: "1100", c2y: "1200" };
      const proof = "0x1234";

      const [, , , unregisteredUser] = await ethers.getSigners();

      await expect(
        token.connect(user1).transferEncrypted(
          unregisteredUser.address,
          newSenderBalance,
          receiverAmount,
          proof
        )
      ).to.be.revertedWith("Receiver not registered");
    });

    it("Should not transfer from unregistered user", async function () {
      const newSenderBalance = { c1x: "500", c1y: "600", c2x: "700", c2y: "800" };
      const receiverAmount = { c1x: "900", c1y: "1000", c2x: "1100", c2y: "1200" };
      const proof = "0x1234";

      const [, , , unregisteredUser] = await ethers.getSigners();

      await expect(
        token.connect(unregisteredUser).transferEncrypted(
          user2.address,
          newSenderBalance,
          receiverAmount,
          proof
        )
      ).to.be.revertedWith("Sender not registered");
    });
  });

  describe("Balance Queries", function () {
    it("Should return zero balance for uninitialized user", async function () {
      await token.connect(user1).registerPublicKey("111", "222");
      
      const balance = await token.getEncryptedBalance(user1.address);
      expect(balance.c1x).to.equal(0);
      expect(balance.c1y).to.equal(0);
      expect(balance.c2x).to.equal(0);
      expect(balance.c2y).to.equal(0);
    });

    it("Should return correct balance after minting", async function () {
      await token.connect(user1).registerPublicKey("111", "222");
      await token.mintEncrypted(user1.address, "100", "200", "300", "400");
      
      const balance = await token.getEncryptedBalance(user1.address);
      expect(balance.c1x).to.equal("100");
      expect(balance.c1y).to.equal("200");
      expect(balance.c2x).to.equal("300");
      expect(balance.c2y).to.equal("400");
    });
  });
});

