// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title CarbonCreditEERC20
 * @dev Créditos de carbono privados
 * Permite a empresas cumplir con regulaciones ambientales sin exponer
 * su huella de carbono exacta ni sus volúmenes de créditos
 */
contract CarbonCreditEERC20 is Ownable {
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
    
    // Información pública del proyecto de créditos de carbono
    struct CarbonProjectInfo {
        string projectId;               // ID del proyecto (puede ser hash)
        string projectType;             // Tipo: Forestación, Renovables, etc.
        string verificationStandard;    // Estándar: VCS, Gold Standard, etc.
        uint256 vintageYear;            // Año de generación de los créditos
        uint256 issuanceDate;
        bool isActive;
    }
    
    // Datos privados de la empresa
    struct CompanyData {
        bytes encryptedCarbonFootprint;     // Huella de carbono encriptada
        bytes encryptedCreditsOwned;        // Créditos poseídos encriptados
        bytes encryptedComplianceTarget;    // Meta de compliance encriptada
        bytes encryptedRetiredCredits;      // Créditos retirados encriptados
        uint256 lastUpdate;
    }
    
    CarbonProjectInfo public projectInfo;
    
    mapping(address => EncryptedBalance) private encryptedBalances;
    mapping(address => PublicKey) public userPublicKeys;
    mapping(address => CompanyData) private companyData;
    mapping(address => bool) public isVerifiedCompany;
    
    // Registro de retiros de créditos (para compliance)
    mapping(bytes32 => bool) public retirementRecords;
    
    event ProjectIssued(string projectId, string projectType, uint256 vintageYear);
    event CompanyRegistered(address indexed company, uint256 publicKeyX, uint256 publicKeyY);
    event EncryptedTrade(address indexed from, address indexed to, bytes32 txId);
    event CreditsRetired(address indexed company, bytes32 retirementId, uint256 timestamp);
    event ComplianceUpdated(address indexed company, uint256 timestamp);
    event CompanyVerified(address indexed company, bool status);
    
    constructor(
        string memory _name,
        string memory _symbol,
        string memory _projectId,
        string memory _projectType,
        string memory _verificationStandard,
        uint256 _vintageYear
    ) Ownable(msg.sender) {
        name = _name;
        symbol = _symbol;
        
        projectInfo = CarbonProjectInfo({
            projectId: _projectId,
            projectType: _projectType,
            verificationStandard: _verificationStandard,
            vintageYear: _vintageYear,
            issuanceDate: block.timestamp,
            isActive: true
        });
        
        emit ProjectIssued(_projectId, _projectType, _vintageYear);
    }
    
    /**
     * @dev Verifica una empresa (solo owner - podría ser un regulador)
     */
    function verifyCompany(address company, bool status) external onlyOwner {
        isVerifiedCompany[company] = status;
        emit CompanyVerified(company, status);
    }
    
    /**
     * @dev Registra una empresa con sus datos privados
     */
    function registerCompany(
        uint256 publicKeyX,
        uint256 publicKeyY,
        bytes memory encryptedCarbonFootprint,
        bytes memory encryptedComplianceTarget
    ) external {
        require(userPublicKeys[msg.sender].x == 0, "Company already registered");
        require(publicKeyX != 0 && publicKeyY != 0, "Invalid public key");
        require(projectInfo.isActive, "Project not active");
        
        userPublicKeys[msg.sender] = PublicKey(publicKeyX, publicKeyY);
        companyData[msg.sender] = CompanyData({
            encryptedCarbonFootprint: encryptedCarbonFootprint,
            encryptedCreditsOwned: "",
            encryptedComplianceTarget: encryptedComplianceTarget,
            encryptedRetiredCredits: "",
            lastUpdate: block.timestamp
        });
        
        emit CompanyRegistered(msg.sender, publicKeyX, publicKeyY);
    }
    
    /**
     * @dev Emite créditos de carbono
     */
    function issueCredits(
        address to,
        uint256 c1x,
        uint256 c1y,
        uint256 c2x,
        uint256 c2y
    ) external onlyOwner {
        require(userPublicKeys[to].x != 0, "Company not registered");
        require(projectInfo.isActive, "Project not active");
        
        encryptedBalances[to] = EncryptedBalance(c1x, c1y, c2x, c2y);
    }
    
    /**
     * @dev Trading privado de créditos de carbono
     */
    function tradeCredits(
        address buyer,
        EncryptedBalance memory newSellerBalance,
        EncryptedBalance memory buyerAmount,
        bytes memory encryptedTradeDetails,
        bytes memory proof
    ) external {
        require(userPublicKeys[msg.sender].x != 0, "Seller not registered");
        require(userPublicKeys[buyer].x != 0, "Buyer not registered");
        require(projectInfo.isActive, "Project not active");
        
        encryptedBalances[msg.sender] = newSellerBalance;
        encryptedBalances[buyer] = EncryptedBalance(
            buyerAmount.c1x,
            buyerAmount.c1y,
            buyerAmount.c2x,
            buyerAmount.c2y
        );
        
        bytes32 txId = keccak256(abi.encodePacked(block.timestamp, msg.sender, buyer));
        emit EncryptedTrade(msg.sender, buyer, txId);
    }
    
    /**
     * @dev Retira créditos de carbono para compliance
     * Los créditos retirados ya no pueden ser vendidos
     */
    function retireCredits(
        EncryptedBalance memory newBalance,
        bytes memory encryptedRetiredAmount,
        bytes memory proof
    ) external {
        require(userPublicKeys[msg.sender].x != 0, "Company not registered");
        require(projectInfo.isActive, "Project not active");
        
        // Actualizar balance después del retiro
        encryptedBalances[msg.sender] = newBalance;
        
        // Actualizar créditos retirados
        companyData[msg.sender].encryptedRetiredCredits = encryptedRetiredAmount;
        companyData[msg.sender].lastUpdate = block.timestamp;
        
        // Generar ID de retiro
        bytes32 retirementId = keccak256(
            abi.encodePacked(block.timestamp, msg.sender, encryptedRetiredAmount)
        );
        retirementRecords[retirementId] = true;
        
        emit CreditsRetired(msg.sender, retirementId, block.timestamp);
    }
    
    /**
     * @dev Actualiza la huella de carbono de una empresa
     */
    function updateCarbonFootprint(bytes memory encryptedCarbonFootprint) external {
        require(userPublicKeys[msg.sender].x != 0, "Company not registered");
        
        companyData[msg.sender].encryptedCarbonFootprint = encryptedCarbonFootprint;
        companyData[msg.sender].lastUpdate = block.timestamp;
        
        emit ComplianceUpdated(msg.sender, block.timestamp);
    }
    
    /**
     * @dev Actualiza la meta de compliance
     */
    function updateComplianceTarget(bytes memory encryptedComplianceTarget) external {
        require(userPublicKeys[msg.sender].x != 0, "Company not registered");
        
        companyData[msg.sender].encryptedComplianceTarget = encryptedComplianceTarget;
        companyData[msg.sender].lastUpdate = block.timestamp;
        
        emit ComplianceUpdated(msg.sender, block.timestamp);
    }
    
    /**
     * @dev Verifica si un retiro de créditos es válido
     */
    function isValidRetirement(bytes32 retirementId) external view returns (bool) {
        return retirementRecords[retirementId];
    }
    
    function getEncryptedBalance(address user) external view returns (EncryptedBalance memory) {
        return encryptedBalances[user];
    }
    
    /**
     * @dev Obtiene los datos privados de la empresa (solo la misma empresa o owner)
     */
    function getCompanyData(address company) external view returns (CompanyData memory) {
        require(
            msg.sender == company || msg.sender == owner(),
            "Not authorized"
        );
        return companyData[company];
    }
}

