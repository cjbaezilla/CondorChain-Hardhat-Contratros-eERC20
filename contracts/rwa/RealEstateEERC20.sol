// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title RealEstateEERC20
 * @dev Tokenización de bienes raíces con privacidad
 * Permite propiedad fraccionada de inmuebles sin revelar información sensible
 * como precio de compra, valoración actual o ingresos por alquiler
 */
contract RealEstateEERC20 is Ownable {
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
    
    // Información pública del inmueble
    struct PropertyInfo {
        string propertyAddress;      // Dirección física (puede ser hash)
        string propertyType;          // Tipo: Residencial, Comercial, Industrial
        uint256 totalTokens;          // Total de tokens (100 = 100% del inmueble)
        uint256 issuanceDate;
        bool isActive;
    }
    
    // Información privada encriptada por inversor
    struct InvestorData {
        bytes encryptedPurchasePrice;    // Precio de compra encriptado
        bytes encryptedCurrentValue;     // Valoración actual encriptada
        bytes encryptedRentalIncome;     // Ingresos por alquiler encriptados
        uint256 lastUpdate;
    }
    
    PropertyInfo public propertyInfo;
    
    mapping(address => EncryptedBalance) private encryptedBalances;
    mapping(address => PublicKey) public userPublicKeys;
    mapping(address => InvestorData) private investorData;
    
    event PropertyIssued(string propertyAddress, string propertyType, uint256 totalTokens);
    event InvestorRegistered(address indexed investor, uint256 publicKeyX, uint256 publicKeyY);
    event EncryptedTransfer(address indexed from, address indexed to, bytes32 txId);
    event RentalIncomeUpdated(address indexed investor, uint256 timestamp);
    event PropertyValueUpdated(uint256 timestamp);
    
    constructor(
        string memory _name,
        string memory _symbol,
        string memory _propertyAddress,
        string memory _propertyType,
        uint256 _totalTokens
    ) Ownable(msg.sender) {
        name = _name;
        symbol = _symbol;
        
        propertyInfo = PropertyInfo({
            propertyAddress: _propertyAddress,
            propertyType: _propertyType,
            totalTokens: _totalTokens,
            issuanceDate: block.timestamp,
            isActive: true
        });
        
        emit PropertyIssued(_propertyAddress, _propertyType, _totalTokens);
    }
    
    /**
     * @dev Registra un inversor con su información encriptada inicial
     */
    function registerInvestor(
        uint256 publicKeyX,
        uint256 publicKeyY,
        bytes memory encryptedPurchasePrice,
        bytes memory encryptedCurrentValue
    ) external {
        require(userPublicKeys[msg.sender].x == 0, "Investor already registered");
        require(publicKeyX != 0 && publicKeyY != 0, "Invalid public key");
        require(propertyInfo.isActive, "Property not active");
        
        userPublicKeys[msg.sender] = PublicKey(publicKeyX, publicKeyY);
        investorData[msg.sender] = InvestorData({
            encryptedPurchasePrice: encryptedPurchasePrice,
            encryptedCurrentValue: encryptedCurrentValue,
            encryptedRentalIncome: "",
            lastUpdate: block.timestamp
        });
        
        emit InvestorRegistered(msg.sender, publicKeyX, publicKeyY);
    }
    
    /**
     * @dev Actualiza los ingresos por alquiler de un inversor
     */
    function updateRentalIncome(bytes memory encryptedRentalIncome) external {
        require(userPublicKeys[msg.sender].x != 0, "Investor not registered");
        
        investorData[msg.sender].encryptedRentalIncome = encryptedRentalIncome;
        investorData[msg.sender].lastUpdate = block.timestamp;
        
        emit RentalIncomeUpdated(msg.sender, block.timestamp);
    }
    
    /**
     * @dev Mint de tokens de propiedad (solo owner - emisor inicial)
     */
    function mintPropertyTokens(
        address to,
        uint256 c1x,
        uint256 c1y,
        uint256 c2x,
        uint256 c2y
    ) external onlyOwner {
        require(userPublicKeys[to].x != 0, "Investor not registered");
        require(propertyInfo.isActive, "Property not active");
        
        encryptedBalances[to] = EncryptedBalance(c1x, c1y, c2x, c2y);
    }
    
    /**
     * @dev Transferencia privada de participación en el inmueble
     * El comprador y vendedor pueden negociar sin revelar el precio a otros
     */
    function transferPropertyShare(
        address to,
        EncryptedBalance memory newSenderBalance,
        EncryptedBalance memory receiverAmount,
        bytes memory saleMetadata,  // Metadata de la venta encriptada
        bytes memory proof
    ) external {
        require(userPublicKeys[msg.sender].x != 0, "Sender not registered");
        require(userPublicKeys[to].x != 0, "Receiver not registered");
        require(propertyInfo.isActive, "Property not active");
        
        encryptedBalances[msg.sender] = newSenderBalance;
        encryptedBalances[to] = EncryptedBalance(
            receiverAmount.c1x,
            receiverAmount.c1y,
            receiverAmount.c2x,
            receiverAmount.c2y
        );
        
        bytes32 txId = keccak256(abi.encodePacked(block.timestamp, msg.sender, to));
        emit EncryptedTransfer(msg.sender, to, txId);
    }
    
    /**
     * @dev Actualiza la valoración del inmueble para un inversor
     */
    function updatePropertyValue(bytes memory encryptedCurrentValue) external {
        require(userPublicKeys[msg.sender].x != 0, "Investor not registered");
        
        investorData[msg.sender].encryptedCurrentValue = encryptedCurrentValue;
        investorData[msg.sender].lastUpdate = block.timestamp;
        
        emit PropertyValueUpdated(block.timestamp);
    }
    
    function getEncryptedBalance(address user) external view returns (EncryptedBalance memory) {
        return encryptedBalances[user];
    }
    
    /**
     * @dev Obtiene los datos privados del inversor (solo el mismo inversor o owner)
     */
    function getInvestorData(address investor) external view returns (InvestorData memory) {
        require(
            msg.sender == investor || msg.sender == owner(),
            "Not authorized"
        );
        return investorData[investor];
    }
}

