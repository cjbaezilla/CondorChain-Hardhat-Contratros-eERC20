// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title EERC20WithMetadata
 * @dev eERC20 con metadata extendida para Real World Assets (RWA)
 * Incluye información adicional sobre el activo subyacente de forma encriptada
 */
contract EERC20WithMetadata is Ownable {
    string public name;
    string public symbol;
    uint8 public decimals;
    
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
    
    // Metadata del RWA
    struct AssetMetadata {
        string assetType;           // Tipo de activo (ej: "Real Estate", "Bond", "Commodity")
        string assetIdentifier;     // Identificador único del activo
        uint256 issuanceDate;       // Fecha de emisión
        bytes encryptedDetails;     // Detalles encriptados del activo
        bool isActive;              // Estado del activo
    }
    
    // Metadata encriptada por usuario (información privada)
    struct UserMetadata {
        bytes encryptedValuation;   // Valoración encriptada
        bytes encryptedIncome;      // Ingresos/rendimientos encriptados
        uint256 lastUpdate;         // Última actualización
    }
    
    mapping(address => EncryptedBalance) private encryptedBalances;
    mapping(address => PublicKey) public userPublicKeys;
    mapping(address => UserMetadata) private userMetadata;
    
    AssetMetadata public assetMetadata;
    
    event UserRegistered(address indexed user, uint256 publicKeyX, uint256 publicKeyY);
    event EncryptedTransfer(address indexed from, address indexed to, bytes encryptedAmount, bytes metadata);
    event MetadataUpdated(address indexed user, uint256 timestamp);
    event AssetMetadataUpdated(string assetType, string identifier);
    
    constructor(
        string memory _name,
        string memory _symbol,
        uint8 _decimals,
        string memory _assetType,
        string memory _assetIdentifier
    ) Ownable(msg.sender) {
        name = _name;
        symbol = _symbol;
        decimals = _decimals;
        
        assetMetadata = AssetMetadata({
            assetType: _assetType,
            assetIdentifier: _assetIdentifier,
            issuanceDate: block.timestamp,
            encryptedDetails: "",
            isActive: true
        });
    }
    
    /**
     * @dev Actualiza los detalles encriptados del activo
     */
    function updateAssetDetails(bytes memory encryptedDetails) external onlyOwner {
        assetMetadata.encryptedDetails = encryptedDetails;
        emit AssetMetadataUpdated(assetMetadata.assetType, assetMetadata.assetIdentifier);
    }
    
    /**
     * @dev Activa o desactiva el activo
     */
    function setAssetActive(bool active) external onlyOwner {
        assetMetadata.isActive = active;
    }
    
    /**
     * @dev Registra usuario con metadata inicial
     */
    function registerPublicKey(
        uint256 publicKeyX,
        uint256 publicKeyY,
        bytes memory encryptedValuation
    ) external {
        require(userPublicKeys[msg.sender].x == 0, "User already registered");
        require(publicKeyX != 0 && publicKeyY != 0, "Invalid public key");
        require(assetMetadata.isActive, "Asset not active");
        
        userPublicKeys[msg.sender] = PublicKey(publicKeyX, publicKeyY);
        userMetadata[msg.sender] = UserMetadata({
            encryptedValuation: encryptedValuation,
            encryptedIncome: "",
            lastUpdate: block.timestamp
        });
        
        emit UserRegistered(msg.sender, publicKeyX, publicKeyY);
    }
    
    /**
     * @dev Actualiza metadata privada del usuario
     */
    function updateUserMetadata(
        bytes memory encryptedValuation,
        bytes memory encryptedIncome
    ) external {
        require(userPublicKeys[msg.sender].x != 0, "User not registered");
        
        userMetadata[msg.sender].encryptedValuation = encryptedValuation;
        userMetadata[msg.sender].encryptedIncome = encryptedIncome;
        userMetadata[msg.sender].lastUpdate = block.timestamp;
        
        emit MetadataUpdated(msg.sender, block.timestamp);
    }
    
    /**
     * @dev Mint con metadata
     */
    function mintEncrypted(
        address to,
        uint256 c1x,
        uint256 c1y,
        uint256 c2x,
        uint256 c2y,
        bytes memory metadata
    ) external onlyOwner {
        require(userPublicKeys[to].x != 0, "User not registered");
        require(assetMetadata.isActive, "Asset not active");
        
        encryptedBalances[to] = EncryptedBalance(c1x, c1y, c2x, c2y);
    }
    
    /**
     * @dev Transferencia con metadata adicional
     */
    function transferEncrypted(
        address to,
        EncryptedBalance memory newSenderBalance,
        EncryptedBalance memory receiverAmount,
        bytes memory metadata,
        bytes memory proof
    ) external {
        require(userPublicKeys[msg.sender].x != 0, "Sender not registered");
        require(userPublicKeys[to].x != 0, "Receiver not registered");
        require(assetMetadata.isActive, "Asset not active");
        
        encryptedBalances[msg.sender] = newSenderBalance;
        encryptedBalances[to] = EncryptedBalance(
            receiverAmount.c1x,
            receiverAmount.c1y,
            receiverAmount.c2x,
            receiverAmount.c2y
        );
        
        emit EncryptedTransfer(
            msg.sender,
            to,
            abi.encodePacked(receiverAmount.c1x, receiverAmount.c1y, receiverAmount.c2x, receiverAmount.c2y),
            metadata
        );
    }
    
    /**
     * @dev Obtiene metadata pública del activo
     */
    function getAssetMetadata() external view returns (
        string memory assetType,
        string memory assetIdentifier,
        uint256 issuanceDate,
        bool isActive
    ) {
        return (
            assetMetadata.assetType,
            assetMetadata.assetIdentifier,
            assetMetadata.issuanceDate,
            assetMetadata.isActive
        );
    }
    
    /**
     * @dev Obtiene metadata encriptada del usuario (solo el mismo usuario)
     */
    function getUserMetadata(address user) external view returns (UserMetadata memory) {
        require(msg.sender == user || msg.sender == owner(), "Not authorized");
        return userMetadata[user];
    }
    
    function getEncryptedBalance(address user) external view returns (EncryptedBalance memory) {
        return encryptedBalances[user];
    }
}

