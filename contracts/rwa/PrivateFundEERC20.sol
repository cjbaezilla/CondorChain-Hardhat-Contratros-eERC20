// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title PrivateFundEERC20
 * @dev Fondos de inversión tokenizados con NAV y holdings privados
 * Permite a inversores institucionales participar sin revelar sus posiciones exactas
 */
contract PrivateFundEERC20 is Ownable {
    string public name;
    string public symbol;
    uint8 public constant decimals = 2;
    
    struct EncryptedBalance {
        uint256 c1x;
        uint256 c1y;
        uint256 c2x;
        uint256 c2y;
    }
    
    struct PublicKey {
        uint256 x;
        uint256 y;
    }
    
    // Información pública del fondo
    struct FundInfo {
        string fundName;
        string fundType;            // Tipo: Hedge, PE, VC, etc.
        string strategy;            // Estrategia de inversión
        address fundManager;
        uint256 inceptionDate;
        uint256 managementFeePercent;  // Fee público (puede ser 0 si es privado)
        bool isActive;
    }
    
    // Datos privados del inversor
    struct InvestorData {
        bytes encryptedNAV;                 // NAV personal encriptado
        bytes encryptedInvestmentAmount;    // Monto invertido encriptado
        bytes encryptedReturns;             // Retornos encriptados
        bytes encryptedFees;                // Fees pagados encriptados
        uint256 entryDate;
        uint256 lastUpdate;
    }
    
    FundInfo public fundInfo;
    
    mapping(address => EncryptedBalance) private encryptedBalances;
    mapping(address => PublicKey) public userPublicKeys;
    mapping(address => InvestorData) private investorData;
    mapping(address => bool) public isAccreditedInvestor;
    
    // NAV actualización (encriptada por inversor)
    uint256 public lastNAVUpdate;
    
    event FundCreated(string fundName, string fundType, address fundManager);
    event InvestorRegistered(address indexed investor, uint256 publicKeyX, uint256 publicKeyY);
    event InvestorAccredited(address indexed investor, bool status);
    event EncryptedTransfer(address indexed from, address indexed to, bytes32 txId);
    event NAVUpdated(address indexed investor, uint256 timestamp);
    event ReturnsDistributed(address indexed investor, uint256 timestamp);
    event FeesCharged(address indexed investor, uint256 timestamp);
    
    constructor(
        string memory _name,
        string memory _symbol,
        string memory _fundName,
        string memory _fundType,
        string memory _strategy,
        address _fundManager,
        uint256 _managementFeePercent
    ) Ownable(msg.sender) {
        require(_fundManager != address(0), "Invalid fund manager");
        
        name = _name;
        symbol = _symbol;
        
        fundInfo = FundInfo({
            fundName: _fundName,
            fundType: _fundType,
            strategy: _strategy,
            fundManager: _fundManager,
            inceptionDate: block.timestamp,
            managementFeePercent: _managementFeePercent,
            isActive: true
        });
        
        lastNAVUpdate = block.timestamp;
        
        emit FundCreated(_fundName, _fundType, _fundManager);
    }
    
    /**
     * @dev Acredita un inversor (solo owner - KYC/AML)
     */
    function accreditInvestor(address investor, bool status) external onlyOwner {
        isAccreditedInvestor[investor] = status;
        emit InvestorAccredited(investor, status);
    }
    
    /**
     * @dev Registra un inversor con su información privada
     */
    function registerInvestor(
        uint256 publicKeyX,
        uint256 publicKeyY,
        bytes memory encryptedInvestmentAmount,
        bytes memory encryptedInitialNAV
    ) external {
        require(userPublicKeys[msg.sender].x == 0, "Investor already registered");
        require(publicKeyX != 0 && publicKeyY != 0, "Invalid public key");
        require(isAccreditedInvestor[msg.sender], "Investor not accredited");
        require(fundInfo.isActive, "Fund not active");
        
        userPublicKeys[msg.sender] = PublicKey(publicKeyX, publicKeyY);
        investorData[msg.sender] = InvestorData({
            encryptedNAV: encryptedInitialNAV,
            encryptedInvestmentAmount: encryptedInvestmentAmount,
            encryptedReturns: "",
            encryptedFees: "",
            entryDate: block.timestamp,
            lastUpdate: block.timestamp
        });
        
        emit InvestorRegistered(msg.sender, publicKeyX, publicKeyY);
    }
    
    /**
     * @dev Emite participaciones del fondo
     */
    function issueShares(
        address to,
        uint256 c1x,
        uint256 c1y,
        uint256 c2x,
        uint256 c2y
    ) external onlyOwner {
        require(userPublicKeys[to].x != 0, "Investor not registered");
        require(isAccreditedInvestor[to], "Investor not accredited");
        require(fundInfo.isActive, "Fund not active");
        
        encryptedBalances[to] = EncryptedBalance(c1x, c1y, c2x, c2y);
    }
    
    /**
     * @dev Transferencia de participaciones en mercado secundario
     */
    function transferShares(
        address buyer,
        EncryptedBalance memory newSellerBalance,
        EncryptedBalance memory buyerAmount,
        bytes memory encryptedTransferPrice,
        bytes memory proof
    ) external {
        require(userPublicKeys[msg.sender].x != 0, "Seller not registered");
        require(userPublicKeys[buyer].x != 0, "Buyer not registered");
        require(isAccreditedInvestor[buyer], "Buyer not accredited");
        require(fundInfo.isActive, "Fund not active");
        
        encryptedBalances[msg.sender] = newSellerBalance;
        encryptedBalances[buyer] = EncryptedBalance(
            buyerAmount.c1x,
            buyerAmount.c1y,
            buyerAmount.c2x,
            buyerAmount.c2y
        );
        
        bytes32 txId = keccak256(abi.encodePacked(block.timestamp, msg.sender, buyer));
        emit EncryptedTransfer(msg.sender, buyer, txId);
    }
    
    /**
     * @dev Actualiza el NAV del inversor (solo fund manager o inversor)
     */
    function updateInvestorNAV(
        address investor,
        bytes memory encryptedNewNAV
    ) external {
        require(
            msg.sender == fundInfo.fundManager || msg.sender == investor,
            "Not authorized"
        );
        require(userPublicKeys[investor].x != 0, "Investor not registered");
        
        investorData[investor].encryptedNAV = encryptedNewNAV;
        investorData[investor].lastUpdate = block.timestamp;
        lastNAVUpdate = block.timestamp;
        
        emit NAVUpdated(investor, block.timestamp);
    }
    
    /**
     * @dev Distribuye retornos encriptados a un inversor
     */
    function distributeReturns(
        address investor,
        bytes memory encryptedReturns
    ) external {
        require(msg.sender == fundInfo.fundManager, "Only fund manager");
        require(userPublicKeys[investor].x != 0, "Investor not registered");
        
        investorData[investor].encryptedReturns = encryptedReturns;
        investorData[investor].lastUpdate = block.timestamp;
        
        emit ReturnsDistributed(investor, block.timestamp);
    }
    
    /**
     * @dev Cobra fees encriptados a un inversor
     */
    function chargeFees(
        address investor,
        bytes memory encryptedFees
    ) external {
        require(msg.sender == fundInfo.fundManager, "Only fund manager");
        require(userPublicKeys[investor].x != 0, "Investor not registered");
        
        investorData[investor].encryptedFees = encryptedFees;
        investorData[investor].lastUpdate = block.timestamp;
        
        emit FeesCharged(investor, block.timestamp);
    }
    
    /**
     * @dev Actualiza el fund manager
     */
    function updateFundManager(address newManager) external onlyOwner {
        require(newManager != address(0), "Invalid manager");
        fundInfo.fundManager = newManager;
    }
    
    /**
     * @dev Cierra el fondo
     */
    function closeFund() external onlyOwner {
        fundInfo.isActive = false;
    }
    
    function getEncryptedBalance(address user) external view returns (EncryptedBalance memory) {
        return encryptedBalances[user];
    }
    
    /**
     * @dev Obtiene los datos privados del inversor (solo el mismo inversor, fund manager o owner)
     */
    function getInvestorData(address investor) external view returns (InvestorData memory) {
        require(
            msg.sender == investor || 
            msg.sender == fundInfo.fundManager || 
            msg.sender == owner(),
            "Not authorized"
        );
        return investorData[investor];
    }
}

