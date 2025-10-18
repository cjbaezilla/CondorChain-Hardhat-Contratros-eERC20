// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title PrivateInvoiceEERC20
 * @dev Factoring con privacidad - Tokenización de facturas
 * Permite crear un mercado secundario de facturas sin exponer
 * información comercial sensible como deudores y montos exactos
 */
contract PrivateInvoiceEERC20 is Ownable {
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
    
    // Información pública de la factura
    struct InvoiceInfo {
        string invoiceId;           // ID único de la factura (puede ser hash)
        string industry;            // Industria (para clasificación)
        uint256 issueDate;
        uint256 dueDate;
        bool isPaid;
        bool isActive;
    }
    
    // Datos privados de la factura
    struct InvoicePrivateData {
        bytes encryptedDebtorId;        // Deudor encriptado
        bytes encryptedInvoiceAmount;   // Monto de la factura encriptado
        bytes encryptedDiscount;        // Descuento aplicado encriptado
        bytes encryptedNetAmount;       // Monto neto encriptado
        uint256 lastUpdate;
    }
    
    InvoiceInfo public invoiceInfo;
    
    mapping(address => EncryptedBalance) private encryptedBalances;
    mapping(address => PublicKey) public userPublicKeys;
    mapping(address => InvoicePrivateData) private holderData;
    
    address public originalCreditor;  // Acreedor original
    address public currentHolder;     // Tenedor actual
    
    event InvoiceIssued(string invoiceId, uint256 dueDate);
    event HolderRegistered(address indexed holder, uint256 publicKeyX, uint256 publicKeyY);
    event InvoiceTransferred(address indexed from, address indexed to, bytes32 txId);
    event InvoicePaid(uint256 timestamp, address indexed paidTo);
    event DiscountApplied(address indexed holder, uint256 timestamp);
    
    constructor(
        string memory _name,
        string memory _symbol,
        string memory _invoiceId,
        string memory _industry,
        uint256 _dueDate,
        address _originalCreditor
    ) Ownable(msg.sender) {
        require(_dueDate > block.timestamp, "Invalid due date");
        require(_originalCreditor != address(0), "Invalid creditor");
        
        name = _name;
        symbol = _symbol;
        originalCreditor = _originalCreditor;
        currentHolder = _originalCreditor;
        
        invoiceInfo = InvoiceInfo({
            invoiceId: _invoiceId,
            industry: _industry,
            issueDate: block.timestamp,
            dueDate: _dueDate,
            isPaid: false,
            isActive: true
        });
        
        emit InvoiceIssued(_invoiceId, _dueDate);
    }
    
    /**
     * @dev Registra un participante con información privada de la factura
     */
    function registerHolder(
        uint256 publicKeyX,
        uint256 publicKeyY,
        bytes memory encryptedDebtorId,
        bytes memory encryptedInvoiceAmount,
        bytes memory encryptedDiscount
    ) external {
        require(userPublicKeys[msg.sender].x == 0, "Holder already registered");
        require(publicKeyX != 0 && publicKeyY != 0, "Invalid public key");
        require(invoiceInfo.isActive, "Invoice not active");
        
        userPublicKeys[msg.sender] = PublicKey(publicKeyX, publicKeyY);
        holderData[msg.sender] = InvoicePrivateData({
            encryptedDebtorId: encryptedDebtorId,
            encryptedInvoiceAmount: encryptedInvoiceAmount,
            encryptedDiscount: encryptedDiscount,
            encryptedNetAmount: "",
            lastUpdate: block.timestamp
        });
        
        emit HolderRegistered(msg.sender, publicKeyX, publicKeyY);
    }
    
    /**
     * @dev Emite el token de factura al acreedor original
     */
    function issueInvoiceToken(
        address to,
        uint256 c1x,
        uint256 c1y,
        uint256 c2x,
        uint256 c2y
    ) external onlyOwner {
        require(to == originalCreditor, "Can only issue to original creditor");
        require(userPublicKeys[to].x != 0, "Holder not registered");
        require(invoiceInfo.isActive, "Invoice not active");
        
        encryptedBalances[to] = EncryptedBalance(c1x, c1y, c2x, c2y);
    }
    
    /**
     * @dev Vende la factura en el mercado secundario (factoring)
     * El comprador aplica un descuento sin que otros sepan el monto exacto
     */
    function sellInvoice(
        address buyer,
        EncryptedBalance memory newSellerBalance,
        EncryptedBalance memory buyerAmount,
        bytes memory encryptedTransactionTerms,  // Términos de la venta encriptados
        bytes memory proof
    ) external {
        require(userPublicKeys[msg.sender].x != 0, "Seller not registered");
        require(userPublicKeys[buyer].x != 0, "Buyer not registered");
        require(invoiceInfo.isActive, "Invoice not active");
        require(!invoiceInfo.isPaid, "Invoice already paid");
        require(block.timestamp < invoiceInfo.dueDate, "Invoice overdue");
        
        encryptedBalances[msg.sender] = newSellerBalance;
        encryptedBalances[buyer] = EncryptedBalance(
            buyerAmount.c1x,
            buyerAmount.c1y,
            buyerAmount.c2x,
            buyerAmount.c2y
        );
        
        currentHolder = buyer;
        
        bytes32 txId = keccak256(abi.encodePacked(block.timestamp, msg.sender, buyer));
        emit InvoiceTransferred(msg.sender, buyer, txId);
    }
    
    /**
     * @dev Actualiza el descuento aplicado por el tenedor actual
     */
    function updateDiscount(bytes memory encryptedNewDiscount) external {
        require(userPublicKeys[msg.sender].x != 0, "Holder not registered");
        require(msg.sender == currentHolder, "Not current holder");
        
        holderData[msg.sender].encryptedDiscount = encryptedNewDiscount;
        holderData[msg.sender].lastUpdate = block.timestamp;
        
        emit DiscountApplied(msg.sender, block.timestamp);
    }
    
    /**
     * @dev Marca la factura como pagada
     * Solo callable por owner (que representa al deudor o sistema de pago)
     */
    function markAsPaid(bytes memory encryptedPaymentConfirmation) external onlyOwner {
        require(invoiceInfo.isActive, "Invoice not active");
        require(!invoiceInfo.isPaid, "Invoice already paid");
        
        invoiceInfo.isPaid = true;
        
        // Actualizar datos del tenedor actual con confirmación de pago
        if (userPublicKeys[currentHolder].x != 0) {
            holderData[currentHolder].encryptedNetAmount = encryptedPaymentConfirmation;
            holderData[currentHolder].lastUpdate = block.timestamp;
        }
        
        emit InvoicePaid(block.timestamp, currentHolder);
    }
    
    function getEncryptedBalance(address user) external view returns (EncryptedBalance memory) {
        return encryptedBalances[user];
    }
    
    /**
     * @dev Obtiene los datos privados del tenedor (solo el mismo tenedor o owner)
     */
    function getHolderData(address holder) external view returns (InvoicePrivateData memory) {
        require(
            msg.sender == holder || msg.sender == owner(),
            "Not authorized"
        );
        return holderData[holder];
    }
    
    /**
     * @dev Verifica si la factura está vencida
     */
    function isOverdue() external view returns (bool) {
        return block.timestamp > invoiceInfo.dueDate && !invoiceInfo.isPaid;
    }
}

