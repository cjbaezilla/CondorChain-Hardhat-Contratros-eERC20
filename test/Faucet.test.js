const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("Faucet", function () {
  let faucet;
  let owner;
  let user1;
  let user2;
  const requestAmount = ethers.parseEther("100"); // 100 tokens
  const blockLimit = 43200; // 43200 blocks

  beforeEach(async function () {
    // Get signers
    [owner, user1, user2] = await ethers.getSigners();

    // Deploy Faucet contract
    const Faucet = await ethers.getContractFactory("Faucet");
    faucet = await Faucet.deploy(requestAmount, blockLimit);
    await faucet.waitForDeployment();

    // Fund the faucet with enough for multiple requests
    await owner.sendTransaction({
      to: await faucet.getAddress(),
      value: ethers.parseEther("200"), // 200 tokens for testing (allows 2 requests)
    });
  });

  describe("Deployment", function () {
    it("Should set the correct owner", async function () {
      expect(await faucet.owner()).to.equal(owner.address);
    });

    it("Should set the correct request amount", async function () {
      expect(await faucet.requestAmount()).to.equal(requestAmount);
    });

    it("Should set the correct block limit", async function () {
      expect(await faucet.blockLimit()).to.equal(blockLimit);
    });

    it("Should receive funds", async function () {
      expect(await faucet.getBalance()).to.equal(ethers.parseEther("200"));
    });

    it("Should revert if request amount is 0", async function () {
      const Faucet = await ethers.getContractFactory("Faucet");
      await expect(Faucet.deploy(0, blockLimit)).to.be.revertedWith(
        "Request amount must be greater than 0"
      );
    });

    it("Should revert if block limit is 0", async function () {
      const Faucet = await ethers.getContractFactory("Faucet");
      await expect(Faucet.deploy(requestAmount, 0)).to.be.revertedWith(
        "Block limit must be greater than 0"
      );
    });
  });

  describe("Request Tokens", function () {
    it("Should allow first-time request", async function () {
      const initialBalance = await ethers.provider.getBalance(user1.address);
      
      await expect(faucet.connect(user1).requestTokens())
        .to.emit(faucet, "TokensRequested")
        .withArgs(user1.address, requestAmount, await ethers.provider.getBlockNumber() + 1);

      const finalBalance = await ethers.provider.getBalance(user1.address);
      expect(finalBalance).to.be.gt(initialBalance);
    });

    it("Should update last request block", async function () {
      await faucet.connect(user1).requestTokens();
      const currentBlock = await ethers.provider.getBlockNumber();
      expect(await faucet.lastRequestBlock(user1.address)).to.equal(currentBlock);
    });

    it("Should prevent request before block limit", async function () {
      await faucet.connect(user1).requestTokens();
      
      await expect(faucet.connect(user1).requestTokens()).to.be.revertedWith(
        "Cannot request tokens yet. Please wait for the block limit to pass"
      );
    });

    it("Should allow multiple users to request", async function () {
      await faucet.connect(user1).requestTokens();
      await expect(faucet.connect(user2).requestTokens()).to.not.be.reverted;
    });

    it("Should revert when faucet has insufficient balance", async function () {
      // Deploy new faucet with no funds
      const Faucet = await ethers.getContractFactory("Faucet");
      const emptyFaucet = await Faucet.deploy(requestAmount, blockLimit);
      await emptyFaucet.waitForDeployment();

      await expect(emptyFaucet.connect(user1).requestTokens()).to.be.revertedWith(
        "Insufficient faucet balance"
      );
    });

    it("Should revert when paused", async function () {
      await faucet.pause();
      await expect(faucet.connect(user1).requestTokens()).to.be.revertedWithCustomError(
        faucet,
        "EnforcedPause"
      );
    });
  });

  describe("View Functions", function () {
    it("Should return true for canRequest on first request", async function () {
      expect(await faucet.canRequest(user1.address)).to.be.true;
    });

    it("Should return false for canRequest before block limit", async function () {
      await faucet.connect(user1).requestTokens();
      expect(await faucet.canRequest(user1.address)).to.be.false;
    });

    it("Should return correct next request block", async function () {
      const currentBlock = await ethers.provider.getBlockNumber();
      expect(await faucet.getNextRequestBlock(user1.address)).to.equal(currentBlock);
      
      await faucet.connect(user1).requestTokens();
      const requestBlock = await ethers.provider.getBlockNumber();
      const nextBlock = await faucet.getNextRequestBlock(user1.address);
      expect(nextBlock).to.equal(requestBlock + blockLimit);
    });

    it("Should return correct blocks until next request", async function () {
      expect(await faucet.getBlocksUntilNextRequest(user1.address)).to.equal(0);
      
      await faucet.connect(user1).requestTokens();
      const blocksUntil = await faucet.getBlocksUntilNextRequest(user1.address);
      expect(blocksUntil).to.equal(blockLimit);
    });

    it("Should return correct contract balance", async function () {
      expect(await faucet.getBalance()).to.equal(ethers.parseEther("200"));
    });
  });

  describe("Admin Functions", function () {
    it("Should allow owner to update request amount", async function () {
      const newAmount = ethers.parseEther("2000");
      
      await expect(faucet.updateRequestAmount(newAmount))
        .to.emit(faucet, "RequestAmountUpdated")
        .withArgs(requestAmount, newAmount);

      expect(await faucet.requestAmount()).to.equal(newAmount);
    });

    it("Should prevent non-owner from updating request amount", async function () {
      const newAmount = ethers.parseEther("2000");
      
      await expect(faucet.connect(user1).updateRequestAmount(newAmount))
        .to.be.revertedWithCustomError(faucet, "OwnableUnauthorizedAccount");
    });

    it("Should revert if new request amount is 0", async function () {
      await expect(faucet.updateRequestAmount(0)).to.be.revertedWith(
        "Request amount must be greater than 0"
      );
    });

    it("Should allow owner to update block limit", async function () {
      const newLimit = 21600;
      
      await expect(faucet.updateBlockLimit(newLimit))
        .to.emit(faucet, "BlockLimitUpdated")
        .withArgs(blockLimit, newLimit);

      expect(await faucet.blockLimit()).to.equal(newLimit);
    });

    it("Should prevent non-owner from updating block limit", async function () {
      await expect(faucet.connect(user1).updateBlockLimit(21600))
        .to.be.revertedWithCustomError(faucet, "OwnableUnauthorizedAccount");
    });

    it("Should revert if new block limit is 0", async function () {
      await expect(faucet.updateBlockLimit(0)).to.be.revertedWith(
        "Block limit must be greater than 0"
      );
    });

    it("Should allow owner to withdraw funds", async function () {
      const withdrawAmount = ethers.parseEther("50");
      const initialOwnerBalance = await ethers.provider.getBalance(owner.address);

      await expect(faucet.withdrawFunds(withdrawAmount))
        .to.emit(faucet, "FundsWithdrawn")
        .withArgs(owner.address, withdrawAmount);

      const finalOwnerBalance = await ethers.provider.getBalance(owner.address);
      expect(finalOwnerBalance).to.be.gt(initialOwnerBalance);
      
      const faucetBalance = await faucet.getBalance();
      expect(faucetBalance).to.equal(ethers.parseEther("150"));
    });

    it("Should prevent non-owner from withdrawing funds", async function () {
      await expect(faucet.connect(user1).withdrawFunds(ethers.parseEther("1000")))
        .to.be.revertedWithCustomError(faucet, "OwnableUnauthorizedAccount");
    });

    it("Should revert withdrawal if amount is 0", async function () {
      await expect(faucet.withdrawFunds(0)).to.be.revertedWith(
        "Amount must be greater than 0"
      );
    });

    it("Should revert withdrawal if insufficient balance", async function () {
      const excessiveAmount = ethers.parseEther("5000");
      await expect(faucet.withdrawFunds(excessiveAmount)).to.be.revertedWith(
        "Insufficient contract balance"
      );
    });

    it("Should allow owner to pause", async function () {
      await faucet.pause();
      expect(await faucet.paused()).to.be.true;
    });

    it("Should allow owner to unpause", async function () {
      await faucet.pause();
      await faucet.unpause();
      expect(await faucet.paused()).to.be.false;
    });

    it("Should prevent non-owner from pausing", async function () {
      await expect(faucet.connect(user1).pause())
        .to.be.revertedWithCustomError(faucet, "OwnableUnauthorizedAccount");
    });

    it("Should prevent non-owner from unpausing", async function () {
      await faucet.pause();
      await expect(faucet.connect(user1).unpause())
        .to.be.revertedWithCustomError(faucet, "OwnableUnauthorizedAccount");
    });
  });

  describe("Receive and Fallback", function () {
    it("Should accept ETH via receive", async function () {
      const sendAmount = ethers.parseEther("1000");
      
      await expect(
        owner.sendTransaction({
          to: await faucet.getAddress(),
          value: sendAmount,
        })
      ).to.emit(faucet, "FundsDeposited")
        .withArgs(owner.address, sendAmount);

      expect(await faucet.getBalance()).to.equal(ethers.parseEther("1200"));
    });

    it("Should accept ETH via fallback", async function () {
      const sendAmount = ethers.parseEther("500");
      
      await expect(
        owner.sendTransaction({
          to: await faucet.getAddress(),
          value: sendAmount,
          data: "0x1234", // Some data to trigger fallback
        })
      ).to.emit(faucet, "FundsDeposited")
        .withArgs(owner.address, sendAmount);
    });
  });
});

