// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title CommodityEERC20
 * @dev Commodities tokenizados con precios privados
 * Permite trading de materias primas (oro, petróleo, etc.) donde
 * los traders pueden mantener sus estrategias y volúmenes en privado
 */
contract CommodityEERC20 is Ownable {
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
    
    // Información pública del commodity
    struct CommodityInfo {
        string commodityType;       // Tipo: Gold, Silver, Oil, Gas, etc.
        string unit;                // Unidad: kg, barrel, troy oz, etc.
        string storageLocation;     // Ubicación del almacén (puede ser hash)
        uint256 issuanceDate;
        bool isActive;
    }
    
    // Datos privados del trader
    struct TraderData {
        bytes encryptedPurchasePrice;   // Precio de compra encriptado
        bytes encryptedCurrentPrice;    // Precio actual encriptado
        bytes encryptedQuantity;        // Cantidad exacta encriptada
        bytes encryptedStorageCosts;    // Costos de almacenamiento encriptados
        uint256 lastUpdate;
    }
    
    CommodityInfo public commodityInfo;
    
    mapping(address => EncryptedBalance) private encryptedBalances;
    mapping(address => PublicKey) public userPublicKeys;
    mapping(address => TraderData) private traderData;
    
    // Oracle para precio de mercado (encriptado por trader)
    mapping(address => bytes) public traderMarketPrice;
    
    event CommodityIssued(string commodityType, string unit, string storageLocation);
    event TraderRegistered(address indexed trader, uint256 publicKeyX, uint256 publicKeyY);
    event EncryptedTrade(address indexed from, address indexed to, bytes32 txId, uint256 timestamp);
    event PriceUpdated(address indexed trader, uint256 timestamp);
    event StorageCostsUpdated(address indexed trader, uint256 timestamp);
    
    constructor(
        string memory _name,
        string memory _symbol,
        string memory _commodityType,
        string memory _unit,
        string memory _storageLocation
    ) Ownable(msg.sender) {
        name = _name;
        symbol = _symbol;
        
        commodityInfo = CommodityInfo({
            commodityType: _commodityType,
            unit: _unit,
            storageLocation: _storageLocation,
            issuanceDate: block.timestamp,
            isActive: true
        });
        
        emit CommodityIssued(_commodityType, _unit, _storageLocation);
    }
    
    /**
     * @dev Registra un trader con su información privada
     */
    function registerTrader(
        uint256 publicKeyX,
        uint256 publicKeyY,
        bytes memory encryptedPurchasePrice,
        bytes memory encryptedQuantity
    ) external {
        require(userPublicKeys[msg.sender].x == 0, "Trader already registered");
        require(publicKeyX != 0 && publicKeyY != 0, "Invalid public key");
        require(commodityInfo.isActive, "Commodity not active");
        
        userPublicKeys[msg.sender] = PublicKey(publicKeyX, publicKeyY);
        traderData[msg.sender] = TraderData({
            encryptedPurchasePrice: encryptedPurchasePrice,
            encryptedCurrentPrice: encryptedPurchasePrice,  // Inicialmente igual al precio de compra
            encryptedQuantity: encryptedQuantity,
            encryptedStorageCosts: "",
            lastUpdate: block.timestamp
        });
        
        emit TraderRegistered(msg.sender, publicKeyX, publicKeyY);
    }
    
    /**
     * @dev Mint de tokens de commodity
     */
    function mintCommodity(
        address to,
        uint256 c1x,
        uint256 c1y,
        uint256 c2x,
        uint256 c2y
    ) external onlyOwner {
        require(userPublicKeys[to].x != 0, "Trader not registered");
        require(commodityInfo.isActive, "Commodity not active");
        
        encryptedBalances[to] = EncryptedBalance(c1x, c1y, c2x, c2y);
    }
    
    /**
     * @dev Trade privado de commodity
     * Comprador y vendedor negocian precio sin revelarlo al mercado
     */
    function tradeCommodity(
        address buyer,
        EncryptedBalance memory newSellerBalance,
        EncryptedBalance memory buyerAmount,
        bytes memory encryptedTradePrice,    // Precio negociado encriptado
        bytes memory encryptedQuantityTraded, // Cantidad traded encriptada
        bytes memory proof
    ) external {
        require(userPublicKeys[msg.sender].x != 0, "Seller not registered");
        require(userPublicKeys[buyer].x != 0, "Buyer not registered");
        require(commodityInfo.isActive, "Commodity not active");
        
        encryptedBalances[msg.sender] = newSellerBalance;
        encryptedBalances[buyer] = EncryptedBalance(
            buyerAmount.c1x,
            buyerAmount.c1y,
            buyerAmount.c2x,
            buyerAmount.c2y
        );
        
        // Actualizar datos del comprador
        traderData[buyer].encryptedPurchasePrice = encryptedTradePrice;
        traderData[buyer].encryptedQuantity = encryptedQuantityTraded;
        traderData[buyer].lastUpdate = block.timestamp;
        
        bytes32 txId = keccak256(abi.encodePacked(block.timestamp, msg.sender, buyer));
        emit EncryptedTrade(msg.sender, buyer, txId, block.timestamp);
    }
    
    /**
     * @dev Actualiza el precio actual del commodity para un trader
     * Permite a cada trader mantener su propia valoración privada
     */
    function updateCurrentPrice(bytes memory encryptedCurrentPrice) external {
        require(userPublicKeys[msg.sender].x != 0, "Trader not registered");
        
        traderData[msg.sender].encryptedCurrentPrice = encryptedCurrentPrice;
        traderData[msg.sender].lastUpdate = block.timestamp;
        traderMarketPrice[msg.sender] = encryptedCurrentPrice;
        
        emit PriceUpdated(msg.sender, block.timestamp);
    }
    
    /**
     * @dev Actualiza los costos de almacenamiento
     */
    function updateStorageCosts(bytes memory encryptedStorageCosts) external {
        require(userPublicKeys[msg.sender].x != 0, "Trader not registered");
        
        traderData[msg.sender].encryptedStorageCosts = encryptedStorageCosts;
        traderData[msg.sender].lastUpdate = block.timestamp;
        
        emit StorageCostsUpdated(msg.sender, block.timestamp);
    }
    
    /**
     * @dev Actualiza la ubicación del almacén (solo owner)
     */
    function updateStorageLocation(string memory newLocation) external onlyOwner {
        commodityInfo.storageLocation = newLocation;
    }
    
    function getEncryptedBalance(address user) external view returns (EncryptedBalance memory) {
        return encryptedBalances[user];
    }
    
    /**
     * @dev Obtiene los datos privados del trader (solo el mismo trader o owner)
     */
    function getTraderData(address trader) external view returns (TraderData memory) {
        require(
            msg.sender == trader || msg.sender == owner(),
            "Not authorized"
        );
        return traderData[trader];
    }
}

