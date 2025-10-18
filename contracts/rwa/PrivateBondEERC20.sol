// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title PrivateBondEERC20
 * @dev Bonos corporativos con términos privados
 * Permite emitir bonos donde solo el tenedor conoce su tasa de interés,
 * vencimiento y pagos de cupones recibidos
 */
contract PrivateBondEERC20 is Ownable {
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
    
    // Información pública del bono
    struct BondInfo {
        string issuer;              // Emisor del bono
        string bondType;            // Tipo de bono (Senior, Subordinado, etc.)
        uint256 totalIssuance;      // Emisión total en tokens
        uint256 issuanceDate;
        uint256 maturityDate;       // Fecha de vencimiento
        bool isActive;
    }
    
    // Términos privados del bono por tenedor
    struct BondTerms {
        bytes encryptedInterestRate;    // Tasa de interés encriptada (puede variar por inversor)
        bytes encryptedFaceValue;       // Valor nominal encriptado
        bytes encryptedCouponPayments;  // Cupones recibidos encriptados
        uint256 lastCouponDate;
    }
    
    BondInfo public bondInfo;
    
    mapping(address => EncryptedBalance) private encryptedBalances;
    mapping(address => PublicKey) public userPublicKeys;
    mapping(address => BondTerms) private bondTerms;
    mapping(address => bool) public hasReceivedCoupon;
    
    uint256 public nextCouponDate;
    uint256 public couponFrequencyDays;
    
    event BondIssued(string issuer, uint256 totalIssuance, uint256 maturityDate);
    event BondHolderRegistered(address indexed holder, uint256 publicKeyX, uint256 publicKeyY);
    event EncryptedTransfer(address indexed from, address indexed to, bytes32 txId);
    event CouponPayment(address indexed holder, uint256 timestamp, bytes encryptedAmount);
    event BondMatured(uint256 timestamp);
    
    constructor(
        string memory _name,
        string memory _symbol,
        string memory _issuer,
        string memory _bondType,
        uint256 _totalIssuance,
        uint256 _maturityDate,
        uint256 _couponFrequencyDays
    ) Ownable(msg.sender) {
        require(_maturityDate > block.timestamp, "Invalid maturity date");
        
        name = _name;
        symbol = _symbol;
        couponFrequencyDays = _couponFrequencyDays;
        
        bondInfo = BondInfo({
            issuer: _issuer,
            bondType: _bondType,
            totalIssuance: _totalIssuance,
            issuanceDate: block.timestamp,
            maturityDate: _maturityDate,
            isActive: true
        });
        
        nextCouponDate = block.timestamp + (_couponFrequencyDays * 1 days);
        
        emit BondIssued(_issuer, _totalIssuance, _maturityDate);
    }
    
    /**
     * @dev Registra un tenedor de bonos con sus términos privados
     */
    function registerBondHolder(
        uint256 publicKeyX,
        uint256 publicKeyY,
        bytes memory encryptedInterestRate,
        bytes memory encryptedFaceValue
    ) external {
        require(userPublicKeys[msg.sender].x == 0, "Holder already registered");
        require(publicKeyX != 0 && publicKeyY != 0, "Invalid public key");
        require(bondInfo.isActive, "Bond not active");
        require(block.timestamp < bondInfo.maturityDate, "Bond matured");
        
        userPublicKeys[msg.sender] = PublicKey(publicKeyX, publicKeyY);
        bondTerms[msg.sender] = BondTerms({
            encryptedInterestRate: encryptedInterestRate,
            encryptedFaceValue: encryptedFaceValue,
            encryptedCouponPayments: "",
            lastCouponDate: 0
        });
        
        emit BondHolderRegistered(msg.sender, publicKeyX, publicKeyY);
    }
    
    /**
     * @dev Emite tokens de bono a un tenedor
     */
    function issueBond(
        address to,
        uint256 c1x,
        uint256 c1y,
        uint256 c2x,
        uint256 c2y
    ) external onlyOwner {
        require(userPublicKeys[to].x != 0, "Holder not registered");
        require(bondInfo.isActive, "Bond not active");
        require(block.timestamp < bondInfo.maturityDate, "Bond matured");
        
        encryptedBalances[to] = EncryptedBalance(c1x, c1y, c2x, c2y);
    }
    
    /**
     * @dev Pago de cupón encriptado
     * Solo el tenedor conoce el monto exacto que recibe
     */
    function payCoupon(
        address holder,
        bytes memory encryptedCouponAmount
    ) external onlyOwner {
        require(userPublicKeys[holder].x != 0, "Holder not registered");
        require(block.timestamp >= nextCouponDate, "Coupon not due yet");
        require(!hasReceivedCoupon[holder], "Coupon already paid");
        
        bondTerms[holder].encryptedCouponPayments = encryptedCouponAmount;
        bondTerms[holder].lastCouponDate = block.timestamp;
        hasReceivedCoupon[holder] = true;
        
        emit CouponPayment(holder, block.timestamp, encryptedCouponAmount);
    }
    
    /**
     * @dev Actualiza la fecha del próximo cupón
     */
    function updateNextCouponDate() external onlyOwner {
        require(block.timestamp >= nextCouponDate, "Current coupon period not over");
        
        nextCouponDate = block.timestamp + (couponFrequencyDays * 1 days);
        
        // Reset coupon received status for all holders (esto es simplificado)
        // En producción, usarías un mapping más sofisticado
    }
    
    /**
     * @dev Transferencia de bono en mercado secundario
     */
    function transferBond(
        address to,
        EncryptedBalance memory newSenderBalance,
        EncryptedBalance memory receiverAmount,
        bytes memory proof
    ) external {
        require(userPublicKeys[msg.sender].x != 0, "Sender not registered");
        require(userPublicKeys[to].x != 0, "Receiver not registered");
        require(bondInfo.isActive, "Bond not active");
        require(block.timestamp < bondInfo.maturityDate, "Bond matured");
        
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
     * @dev Madura el bono (callable por owner al vencimiento)
     */
    function matureBond() external onlyOwner {
        require(block.timestamp >= bondInfo.maturityDate, "Bond not yet matured");
        require(bondInfo.isActive, "Bond already matured");
        
        bondInfo.isActive = false;
        emit BondMatured(block.timestamp);
    }
    
    function getEncryptedBalance(address user) external view returns (EncryptedBalance memory) {
        return encryptedBalances[user];
    }
    
    /**
     * @dev Obtiene los términos del bono (solo el mismo tenedor o owner)
     */
    function getBondTerms(address holder) external view returns (BondTerms memory) {
        require(
            msg.sender == holder || msg.sender == owner(),
            "Not authorized"
        );
        return bondTerms[holder];
    }
    
    /**
     * @dev Verifica si el bono ha vencido
     */
    function isMatured() external view returns (bool) {
        return block.timestamp >= bondInfo.maturityDate;
    }
}

