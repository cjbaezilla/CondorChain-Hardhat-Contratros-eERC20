// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title IPEERC20
 * @dev Propiedad Intelectual tokenizada con regalías privadas
 * Permite tokenizar patentes, marcas, derechos de autor y recibir
 * regalías sin revelar términos comerciales a competidores
 */
contract IPEERC20 is Ownable {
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
    
    // Información pública de la IP
    struct IPInfo {
        string ipType;              // Tipo: Patent, Trademark, Copyright, Trade Secret
        string ipIdentifier;        // Número de registro o identificador
        string jurisdiction;        // Jurisdicción
        address creator;            // Creador original
        uint256 registrationDate;
        uint256 expirationDate;     // Fecha de expiración (si aplica)
        bool isActive;
    }
    
    // Datos privados del propietario de IP
    struct OwnerData {
        bytes encryptedValuation;           // Valoración encriptada
        bytes encryptedRoyaltyRate;         // Tasa de regalías encriptada
        bytes encryptedLicenseRevenue;      // Ingresos por licencias encriptados
        bytes encryptedLicensees;           // Licenciatarios encriptados
        uint256 lastUpdate;
    }
    
    // Acuerdo de licencia privado
    struct LicenseAgreement {
        bytes encryptedTerms;               // Términos encriptados
        bytes encryptedRoyaltyAmount;       // Monto de regalías encriptado
        address licensee;
        uint256 startDate;
        uint256 endDate;
        bool isActive;
    }
    
    IPInfo public ipInfo;
    
    mapping(address => EncryptedBalance) private encryptedBalances;
    mapping(address => PublicKey) public userPublicKeys;
    mapping(address => OwnerData) private ownerData;
    mapping(bytes32 => LicenseAgreement) private licenses;
    
    // Registro de pagos de regalías
    mapping(address => mapping(uint256 => bytes)) private royaltyPayments; // owner => period => encrypted amount
    
    event IPTokenized(string ipType, string ipIdentifier, address creator);
    event OwnerRegistered(address indexed owner, uint256 publicKeyX, uint256 publicKeyY);
    event EncryptedTransfer(address indexed from, address indexed to, bytes32 txId);
    event LicenseIssued(bytes32 indexed licenseId, address indexed licensee, uint256 endDate);
    event RoyaltyPaid(address indexed owner, bytes32 indexed licenseId, uint256 period);
    event IPRenewed(uint256 newExpirationDate);
    
    constructor(
        string memory _name,
        string memory _symbol,
        string memory _ipType,
        string memory _ipIdentifier,
        string memory _jurisdiction,
        address _creator,
        uint256 _expirationDate
    ) Ownable(msg.sender) {
        require(_creator != address(0), "Invalid creator");
        
        name = _name;
        symbol = _symbol;
        
        ipInfo = IPInfo({
            ipType: _ipType,
            ipIdentifier: _ipIdentifier,
            jurisdiction: _jurisdiction,
            creator: _creator,
            registrationDate: block.timestamp,
            expirationDate: _expirationDate,
            isActive: true
        });
        
        emit IPTokenized(_ipType, _ipIdentifier, _creator);
    }
    
    /**
     * @dev Registra un propietario de IP
     */
    function registerIPOwner(
        uint256 publicKeyX,
        uint256 publicKeyY,
        bytes memory encryptedValuation,
        bytes memory encryptedRoyaltyRate
    ) external {
        require(userPublicKeys[msg.sender].x == 0, "Owner already registered");
        require(publicKeyX != 0 && publicKeyY != 0, "Invalid public key");
        require(ipInfo.isActive, "IP not active");
        
        userPublicKeys[msg.sender] = PublicKey(publicKeyX, publicKeyY);
        ownerData[msg.sender] = OwnerData({
            encryptedValuation: encryptedValuation,
            encryptedRoyaltyRate: encryptedRoyaltyRate,
            encryptedLicenseRevenue: "",
            encryptedLicensees: "",
            lastUpdate: block.timestamp
        });
        
        emit OwnerRegistered(msg.sender, publicKeyX, publicKeyY);
    }
    
    /**
     * @dev Tokeniza la propiedad intelectual
     */
    function tokenizeIP(
        address to,
        uint256 c1x,
        uint256 c1y,
        uint256 c2x,
        uint256 c2y
    ) external onlyOwner {
        require(userPublicKeys[to].x != 0, "Owner not registered");
        require(ipInfo.isActive, "IP not active");
        
        encryptedBalances[to] = EncryptedBalance(c1x, c1y, c2x, c2y);
    }
    
    /**
     * @dev Emite una licencia de uso de la IP
     */
    function issueLicense(
        address licensee,
        bytes memory encryptedTerms,
        bytes memory encryptedRoyaltyAmount,
        uint256 endDate
    ) external {
        require(userPublicKeys[msg.sender].x != 0, "Owner not registered");
        require(userPublicKeys[licensee].x != 0, "Licensee not registered");
        require(ipInfo.isActive, "IP not active");
        require(endDate > block.timestamp, "Invalid end date");
        
        bytes32 licenseId = keccak256(
            abi.encodePacked(block.timestamp, msg.sender, licensee)
        );
        
        licenses[licenseId] = LicenseAgreement({
            encryptedTerms: encryptedTerms,
            encryptedRoyaltyAmount: encryptedRoyaltyAmount,
            licensee: licensee,
            startDate: block.timestamp,
            endDate: endDate,
            isActive: true
        });
        
        emit LicenseIssued(licenseId, licensee, endDate);
    }
    
    /**
     * @dev Paga regalías por una licencia
     */
    function payRoyalty(
        bytes32 licenseId,
        bytes memory encryptedPaymentAmount,
        uint256 period
    ) external {
        require(licenses[licenseId].isActive, "License not active");
        require(licenses[licenseId].licensee == msg.sender, "Not the licensee");
        require(block.timestamp <= licenses[licenseId].endDate, "License expired");
        
        // Registrar el pago encriptado
        address ipOwner = address(0); // En producción, necesitarías rastrear esto
        royaltyPayments[ipOwner][period] = encryptedPaymentAmount;
        
        emit RoyaltyPaid(ipOwner, licenseId, period);
    }
    
    /**
     * @dev Actualiza los ingresos por licencias
     */
    function updateLicenseRevenue(bytes memory encryptedLicenseRevenue) external {
        require(userPublicKeys[msg.sender].x != 0, "Owner not registered");
        
        ownerData[msg.sender].encryptedLicenseRevenue = encryptedLicenseRevenue;
        ownerData[msg.sender].lastUpdate = block.timestamp;
    }
    
    /**
     * @dev Actualiza la valoración de la IP
     */
    function updateValuation(bytes memory encryptedValuation) external {
        require(userPublicKeys[msg.sender].x != 0, "Owner not registered");
        
        ownerData[msg.sender].encryptedValuation = encryptedValuation;
        ownerData[msg.sender].lastUpdate = block.timestamp;
    }
    
    /**
     * @dev Transfiere propiedad de la IP
     */
    function transferIP(
        address buyer,
        EncryptedBalance memory newSellerBalance,
        EncryptedBalance memory buyerAmount,
        bytes memory encryptedTransferTerms,
        bytes memory proof
    ) external {
        require(userPublicKeys[msg.sender].x != 0, "Seller not registered");
        require(userPublicKeys[buyer].x != 0, "Buyer not registered");
        require(ipInfo.isActive, "IP not active");
        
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
     * @dev Renueva la IP (extiende expiración)
     */
    function renewIP(uint256 newExpirationDate) external onlyOwner {
        require(newExpirationDate > ipInfo.expirationDate, "Invalid expiration date");
        
        ipInfo.expirationDate = newExpirationDate;
        emit IPRenewed(newExpirationDate);
    }
    
    /**
     * @dev Termina una licencia
     */
    function terminateLicense(bytes32 licenseId) external {
        require(licenses[licenseId].isActive, "License not active");
        require(
            msg.sender == owner() || 
            block.timestamp > licenses[licenseId].endDate,
            "Cannot terminate yet"
        );
        
        licenses[licenseId].isActive = false;
    }
    
    function getEncryptedBalance(address user) external view returns (EncryptedBalance memory) {
        return encryptedBalances[user];
    }
    
    /**
     * @dev Obtiene los datos del propietario (solo el mismo propietario o owner)
     */
    function getOwnerData(address ipOwner) external view returns (OwnerData memory) {
        require(
            msg.sender == ipOwner || msg.sender == owner(),
            "Not authorized"
        );
        return ownerData[ipOwner];
    }
    
    /**
     * @dev Obtiene los datos de una licencia (solo licensee, IP owner o contract owner)
     */
    function getLicenseData(bytes32 licenseId) external view returns (LicenseAgreement memory) {
        require(
            msg.sender == licenses[licenseId].licensee || msg.sender == owner(),
            "Not authorized"
        );
        return licenses[licenseId];
    }
    
    /**
     * @dev Verifica si la IP ha expirado
     */
    function hasExpired() external view returns (bool) {
        return block.timestamp > ipInfo.expirationDate;
    }
}

