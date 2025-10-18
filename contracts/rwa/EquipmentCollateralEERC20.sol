// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title EquipmentCollateralEERC20
 * @dev Equipamiento industrial tokenizado para préstamos colateralizados
 * Permite usar maquinaria y equipo como garantía sin revelar
 * valor exacto, condición o términos de financiamiento
 */
contract EquipmentCollateralEERC20 is Ownable {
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
    
    // Información pública del equipo
    struct EquipmentInfo {
        string equipmentType;       // Tipo: Maquinaria, Vehículos, IT, etc.
        string manufacturer;        // Fabricante
        string modelYear;           // Año del modelo
        uint256 tokenizationDate;
        bool isActive;
    }
    
    // Datos privados del propietario/prestamista
    struct OwnerData {
        bytes encryptedPurchaseValue;       // Valor de compra encriptado
        bytes encryptedCurrentValue;        // Valor actual encriptado
        bytes encryptedConditionReport;     // Reporte de condición encriptado
        bytes encryptedMaintenanceCosts;    // Costos de mantenimiento encriptados
        uint256 lastInspection;
        uint256 lastUpdate;
    }
    
    // Datos del préstamo colateralizado
    struct CollateralLoanData {
        bytes encryptedLoanAmount;          // Monto del préstamo encriptado
        bytes encryptedInterestRate;        // Tasa de interés encriptada
        bytes encryptedLTV;                 // Loan-to-Value ratio encriptado
        address lender;
        uint256 loanDate;
        uint256 maturityDate;
        bool isActive;
    }
    
    EquipmentInfo public equipmentInfo;
    
    mapping(address => EncryptedBalance) private encryptedBalances;
    mapping(address => PublicKey) public userPublicKeys;
    mapping(address => OwnerData) private ownerData;
    mapping(address => CollateralLoanData) private loanData;
    
    // Registro de inspecciones
    mapping(bytes32 => bool) public inspectionRecords;
    
    event EquipmentTokenized(string equipmentType, string manufacturer, string modelYear);
    event OwnerRegistered(address indexed owner, uint256 publicKeyX, uint256 publicKeyY);
    event EncryptedTransfer(address indexed from, address indexed to, bytes32 txId);
    event LoanIssued(address indexed borrower, address indexed lender, uint256 maturityDate);
    event InspectionCompleted(address indexed owner, bytes32 inspectionId, uint256 timestamp);
    event LoanRepaid(address indexed borrower, uint256 timestamp);
    event CollateralSeized(address indexed borrower, address indexed lender, uint256 timestamp);
    
    constructor(
        string memory _name,
        string memory _symbol,
        string memory _equipmentType,
        string memory _manufacturer,
        string memory _modelYear
    ) Ownable(msg.sender) {
        name = _name;
        symbol = _symbol;
        
        equipmentInfo = EquipmentInfo({
            equipmentType: _equipmentType,
            manufacturer: _manufacturer,
            modelYear: _modelYear,
            tokenizationDate: block.timestamp,
            isActive: true
        });
        
        emit EquipmentTokenized(_equipmentType, _manufacturer, _modelYear);
    }
    
    /**
     * @dev Registra un propietario con datos del equipo
     */
    function registerOwner(
        uint256 publicKeyX,
        uint256 publicKeyY,
        bytes memory encryptedPurchaseValue,
        bytes memory encryptedCurrentValue,
        bytes memory encryptedConditionReport
    ) external {
        require(userPublicKeys[msg.sender].x == 0, "Owner already registered");
        require(publicKeyX != 0 && publicKeyY != 0, "Invalid public key");
        require(equipmentInfo.isActive, "Equipment not active");
        
        userPublicKeys[msg.sender] = PublicKey(publicKeyX, publicKeyY);
        ownerData[msg.sender] = OwnerData({
            encryptedPurchaseValue: encryptedPurchaseValue,
            encryptedCurrentValue: encryptedCurrentValue,
            encryptedConditionReport: encryptedConditionReport,
            encryptedMaintenanceCosts: "",
            lastInspection: block.timestamp,
            lastUpdate: block.timestamp
        });
        
        emit OwnerRegistered(msg.sender, publicKeyX, publicKeyY);
    }
    
    /**
     * @dev Tokeniza el equipo
     */
    function tokenizeEquipment(
        address to,
        uint256 c1x,
        uint256 c1y,
        uint256 c2x,
        uint256 c2y
    ) external onlyOwner {
        require(userPublicKeys[to].x != 0, "Owner not registered");
        require(equipmentInfo.isActive, "Equipment not active");
        
        encryptedBalances[to] = EncryptedBalance(c1x, c1y, c2x, c2y);
    }
    
    /**
     * @dev Crea un préstamo colateralizado con el equipo
     */
    function createCollateralLoan(
        address lender,
        bytes memory encryptedLoanAmount,
        bytes memory encryptedInterestRate,
        bytes memory encryptedLTV,
        uint256 maturityDate
    ) external {
        require(userPublicKeys[msg.sender].x != 0, "Borrower not registered");
        require(userPublicKeys[lender].x != 0, "Lender not registered");
        require(equipmentInfo.isActive, "Equipment not active");
        require(maturityDate > block.timestamp, "Invalid maturity date");
        require(!loanData[msg.sender].isActive, "Existing active loan");
        
        loanData[msg.sender] = CollateralLoanData({
            encryptedLoanAmount: encryptedLoanAmount,
            encryptedInterestRate: encryptedInterestRate,
            encryptedLTV: encryptedLTV,
            lender: lender,
            loanDate: block.timestamp,
            maturityDate: maturityDate,
            isActive: true
        });
        
        emit LoanIssued(msg.sender, lender, maturityDate);
    }
    
    /**
     * @dev Actualiza la valoración del equipo
     */
    function updateEquipmentValue(bytes memory encryptedCurrentValue) external {
        require(userPublicKeys[msg.sender].x != 0, "Owner not registered");
        
        ownerData[msg.sender].encryptedCurrentValue = encryptedCurrentValue;
        ownerData[msg.sender].lastUpdate = block.timestamp;
    }
    
    /**
     * @dev Registra una inspección del equipo
     */
    function recordInspection(bytes memory encryptedConditionReport) external {
        require(userPublicKeys[msg.sender].x != 0, "Owner not registered");
        
        ownerData[msg.sender].encryptedConditionReport = encryptedConditionReport;
        ownerData[msg.sender].lastInspection = block.timestamp;
        ownerData[msg.sender].lastUpdate = block.timestamp;
        
        bytes32 inspectionId = keccak256(
            abi.encodePacked(block.timestamp, msg.sender, encryptedConditionReport)
        );
        inspectionRecords[inspectionId] = true;
        
        emit InspectionCompleted(msg.sender, inspectionId, block.timestamp);
    }
    
    /**
     * @dev Actualiza costos de mantenimiento
     */
    function updateMaintenanceCosts(bytes memory encryptedMaintenanceCosts) external {
        require(userPublicKeys[msg.sender].x != 0, "Owner not registered");
        
        ownerData[msg.sender].encryptedMaintenanceCosts = encryptedMaintenanceCosts;
        ownerData[msg.sender].lastUpdate = block.timestamp;
    }
    
    /**
     * @dev Repaga el préstamo
     */
    function repayLoan(bytes memory encryptedRepaymentProof) external {
        require(loanData[msg.sender].isActive, "No active loan");
        
        loanData[msg.sender].isActive = false;
        emit LoanRepaid(msg.sender, block.timestamp);
    }
    
    /**
     * @dev Ejecuta el colateral (solo lender si default)
     */
    function seizeCollateral(address borrower) external {
        require(loanData[borrower].isActive, "No active loan");
        require(loanData[borrower].lender == msg.sender, "Not the lender");
        require(block.timestamp > loanData[borrower].maturityDate, "Loan not matured");
        
        // Transferir tokens al lender
        encryptedBalances[msg.sender] = encryptedBalances[borrower];
        encryptedBalances[borrower] = EncryptedBalance(0, 0, 0, 0);
        
        loanData[borrower].isActive = false;
        
        emit CollateralSeized(borrower, msg.sender, block.timestamp);
    }
    
    /**
     * @dev Transferencia de propiedad del equipo
     */
    function transferEquipment(
        address buyer,
        EncryptedBalance memory newSellerBalance,
        EncryptedBalance memory buyerAmount,
        bytes memory proof
    ) external {
        require(userPublicKeys[msg.sender].x != 0, "Seller not registered");
        require(userPublicKeys[buyer].x != 0, "Buyer not registered");
        require(!loanData[msg.sender].isActive, "Active loan exists");
        require(equipmentInfo.isActive, "Equipment not active");
        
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
    
    function getEncryptedBalance(address user) external view returns (EncryptedBalance memory) {
        return encryptedBalances[user];
    }
    
    /**
     * @dev Obtiene los datos del propietario (solo el mismo propietario o owner)
     */
    function getOwnerData(address equipOwner) external view returns (OwnerData memory) {
        require(
            msg.sender == equipOwner || msg.sender == owner(),
            "Not authorized"
        );
        return ownerData[equipOwner];
    }
    
    /**
     * @dev Obtiene los datos del préstamo (solo borrower, lender o owner)
     */
    function getLoanData(address borrower) external view returns (CollateralLoanData memory) {
        require(
            msg.sender == borrower || 
            msg.sender == loanData[borrower].lender ||
            msg.sender == owner(),
            "Not authorized"
        );
        return loanData[borrower];
    }
}

