// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import "@openzeppelin/contracts/access/AccessControl.sol";
import "@openzeppelin/contracts/utils/Pausable.sol";

/**
 * @title AdvancedEERC20
 * @dev Implementación avanzada de eERC20 con características adicionales:
 * - Control de acceso basado en roles
 * - Pausable para emergencias
 * - Funcionalidad de burn
 * - Auditor para compliance
 */
contract AdvancedEERC20 is AccessControl, Pausable {
    bytes32 public constant MINTER_ROLE = keccak256("MINTER_ROLE");
    bytes32 public constant PAUSER_ROLE = keccak256("PAUSER_ROLE");
    bytes32 public constant AUDITOR_ROLE = keccak256("AUDITOR_ROLE");
    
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
    
    struct AuditorData {
        uint256 c1x;  // Copia del monto encriptada para el auditor
        uint256 c1y;
        uint256 c2x;
        uint256 c2y;
    }
    
    mapping(address => EncryptedBalance) private encryptedBalances;
    mapping(address => PublicKey) public userPublicKeys;
    mapping(bytes32 => AuditorData) public auditTrail; // txHash => encrypted data for auditor
    
    address public auditor;
    PublicKey public auditorPublicKey;
    
    uint256 public totalTransactions;
    
    event UserRegistered(address indexed user, uint256 publicKeyX, uint256 publicKeyY);
    event EncryptedTransfer(address indexed from, address indexed to, bytes32 txId, bytes encryptedAmount);
    event EncryptedMint(address indexed to, bytes32 txId, bytes encryptedAmount);
    event EncryptedBurn(address indexed from, bytes32 txId, bytes encryptedAmount);
    event AuditorSet(address indexed auditor, uint256 publicKeyX, uint256 publicKeyY);
    event AuditDataStored(bytes32 indexed txId, address indexed auditor);
    
    constructor(
        string memory _name,
        string memory _symbol,
        uint8 _decimals
    ) {
        name = _name;
        symbol = _symbol;
        decimals = _decimals;
        
        _grantRole(DEFAULT_ADMIN_ROLE, msg.sender);
        _grantRole(MINTER_ROLE, msg.sender);
        _grantRole(PAUSER_ROLE, msg.sender);
    }
    
    /**
     * @dev Establece el auditor y su clave pública
     */
    function setAuditor(
        address _auditor,
        uint256 publicKeyX,
        uint256 publicKeyY
    ) external onlyRole(DEFAULT_ADMIN_ROLE) {
        require(_auditor != address(0), "Invalid auditor address");
        require(publicKeyX != 0 && publicKeyY != 0, "Invalid public key");
        
        auditor = _auditor;
        auditorPublicKey = PublicKey(publicKeyX, publicKeyY);
        
        _grantRole(AUDITOR_ROLE, _auditor);
        emit AuditorSet(_auditor, publicKeyX, publicKeyY);
    }
    
    /**
     * @dev Registra una clave pública para un usuario
     */
    function registerPublicKey(uint256 publicKeyX, uint256 publicKeyY) external {
        require(userPublicKeys[msg.sender].x == 0, "User already registered");
        require(publicKeyX != 0 && publicKeyY != 0, "Invalid public key");
        
        userPublicKeys[msg.sender] = PublicKey(publicKeyX, publicKeyY);
        emit UserRegistered(msg.sender, publicKeyX, publicKeyY);
    }
    
    /**
     * @dev Mint de tokens encriptados con datos de auditoría
     */
    function mintEncrypted(
        address to,
        uint256 c1x,
        uint256 c1y,
        uint256 c2x,
        uint256 c2y,
        AuditorData memory auditorData
    ) external onlyRole(MINTER_ROLE) whenNotPaused {
        require(userPublicKeys[to].x != 0, "User not registered");
        
        encryptedBalances[to] = EncryptedBalance(c1x, c1y, c2x, c2y);
        
        bytes32 txId = keccak256(abi.encodePacked(block.timestamp, totalTransactions++, to));
        
        // Guardar datos para auditoría
        if (auditor != address(0)) {
            auditTrail[txId] = auditorData;
            emit AuditDataStored(txId, auditor);
        }
        
        emit EncryptedMint(to, txId, abi.encodePacked(c1x, c1y, c2x, c2y));
    }
    
    /**
     * @dev Transferencia encriptada con auditoría
     */
    function transferEncrypted(
        address to,
        EncryptedBalance memory newSenderBalance,
        EncryptedBalance memory receiverAmount,
        AuditorData memory auditorData,
        bytes memory proof
    ) external whenNotPaused {
        require(userPublicKeys[msg.sender].x != 0, "Sender not registered");
        require(userPublicKeys[to].x != 0, "Receiver not registered");
        
        encryptedBalances[msg.sender] = newSenderBalance;
        encryptedBalances[to] = EncryptedBalance(
            receiverAmount.c1x,
            receiverAmount.c1y,
            receiverAmount.c2x,
            receiverAmount.c2y
        );
        
        bytes32 txId = keccak256(abi.encodePacked(block.timestamp, totalTransactions++, msg.sender, to));
        
        // Guardar datos para auditoría
        if (auditor != address(0)) {
            auditTrail[txId] = auditorData;
            emit AuditDataStored(txId, auditor);
        }
        
        emit EncryptedTransfer(
            msg.sender,
            to,
            txId,
            abi.encodePacked(
                receiverAmount.c1x,
                receiverAmount.c1y,
                receiverAmount.c2x,
                receiverAmount.c2y
            )
        );
    }
    
    /**
     * @dev Burn de tokens encriptados
     */
    function burnEncrypted(
        uint256 c1x,
        uint256 c1y,
        uint256 c2x,
        uint256 c2y,
        AuditorData memory auditorData,
        bytes memory proof
    ) external whenNotPaused {
        require(userPublicKeys[msg.sender].x != 0, "User not registered");
        
        // Actualizar balance (en una implementación real, restaría el monto)
        encryptedBalances[msg.sender] = EncryptedBalance(c1x, c1y, c2x, c2y);
        
        bytes32 txId = keccak256(abi.encodePacked(block.timestamp, totalTransactions++, msg.sender));
        
        // Guardar datos para auditoría
        if (auditor != address(0)) {
            auditTrail[txId] = auditorData;
            emit AuditDataStored(txId, auditor);
        }
        
        emit EncryptedBurn(msg.sender, txId, abi.encodePacked(c1x, c1y, c2x, c2y));
    }
    
    /**
     * @dev Permite al auditor obtener datos de una transacción
     */
    function getAuditData(bytes32 txId) external view onlyRole(AUDITOR_ROLE) returns (AuditorData memory) {
        return auditTrail[txId];
    }
    
    function getEncryptedBalance(address user) external view returns (EncryptedBalance memory) {
        return encryptedBalances[user];
    }
    
    function pause() external onlyRole(PAUSER_ROLE) {
        _pause();
    }
    
    function unpause() external onlyRole(PAUSER_ROLE) {
        _unpause();
    }
}

