// SPDX-License-Identifier: MIT

pragma solidity >=0.8.2 <0.9.0;


contract KipuBank {
    
    /// @notice The maximum amount of ETH a user can withdraw in a single transaction.
    /// @dev Set once during contract deployment and cannot be changed.
    uint256 public immutable withdrawalLimit;

    /// @notice The maximum total amount of ETH that can be deposited into the entire bank.
    /// @dev Set once during contract deployment and cannot be changed.
    uint256 public immutable bankCap;

    /// @notice Maps a user's address to their balance in the bank
    mapping(address => uint256) private s_balances;

    
    /// @notice The total amount of ETH currently held by the contract
    uint256 private s_totalSupply;

    
    /// @notice The total number of successful deposits made to the bank
    uint256 public depositCount;

    
    /// @notice The total number of successful withdrawals made from the bank
    uint256 public withdrawalCount;


    // EVENTS

    /// @notice Emitted when a user successfully deposits funds.
    /// @param user The address of the user who deposited.
    /// @param amount The amount deposited in wei.
    event Deposit(address indexed user, uint256 amount);

    
    /// @notice Emitted when a user successfully withdraws funds.
    /// @param user The address of the user who withdrew.
    /// @param amount The amount withdrawn in wei.
    event Withdrawal(address indexed user, uint256 amount);

    
    //ERRORS:

    /// @notice Thrown when a deposit amount is zero
    error KipuBank__DepositAmountMustBeGreaterThanZero();
    /// @notice Thrown when a deposit would exceed the banks total capacity
    error KipuBank__BankCapExceeded();
    /// @notice Thrown when a withdrawn amount is equal to zero
    error KipuBank__WithdrawAmountZero();
    /// @notice Thrown when a withdrawal amount exceeds the per-transaction limit
    error KipuBank__WithdrawalAmountExceedsLimit();
    /// @notice Thrown when a user tries to withdraw more than their balance
    error KipuBank__InsufficientBalance();
    /// @notice Thrown when the native token transfer fails
    error KipuBank__TransferFailed();

    // MODIFIER
    /// @notice Modifier to check if a deposit is valid
    /// @param _amount The amount being deposit
    /// @dev It checks if the amount is greater than zero and if it respects the bankcap
    modifier whenDepositAllowed(uint256 _amount) {
        if (_amount == 0) {
            revert KipuBank__DepositAmountMustBeGreaterThanZero();
        }
        if (s_totalSupply + _amount > bankCap) {
            revert KipuBank__BankCapExceeded();
        }
        _;
    }


    // CONSTRUCTOR

    /// @notice Initializes the KipuBank contract
    /// @param _initialBankCap The total capacity of the bank
    /// @param _initialWithdrawalLimit The maximum withdrawal amount per transaction
    constructor(uint256 _initialBankCap, uint256 _initialWithdrawalLimit) {
        bankCap = _initialBankCap;
        withdrawalLimit = _initialWithdrawalLimit;
    }


    // EXTERNAL FUNCTIONS

    /// @notice Allows a user to deposit ETH into their personal vault.
    /// @dev The amount is sent as the value of the transaction (msg.value).
    /// The function will revert if the deposit amount is zero or if it exceeds the bank cap.
    function deposit() external payable whenDepositAllowed(msg.value) {
        // Effects
        s_balances[msg.sender] += msg.value;
        s_totalSupply += msg.value;

        // Interaction (none in this case, but we call our private function)
        _logTransaction(msg.sender, msg.value, true);
    }

    
    /// @notice Allows a user to withdraw a specified amount of ETH from their vault
    /// @param _amount The amount of ETH to withdraw
    /// @dev Follows the Checks-Effects-Interactions pattern.
    /// It will revert if the amount exceeds the withdrawal limit or the user's balance.
    function withdraw(uint256 _amount) external {
        // Checks
        if (_amount == 0) {
            revert KipuBank__WithdrawAmountZero();
        }
        if (_amount > withdrawalLimit) {
            revert KipuBank__WithdrawalAmountExceedsLimit();
        }
        if (_amount > s_balances[msg.sender]) {
            revert KipuBank__InsufficientBalance();
        }

        s_balances[msg.sender] -= _amount;
        s_totalSupply -= _amount;
        _logTransaction(msg.sender, _amount, false);

        
        (bool success, ) = msg.sender.call{value: _amount}("");
        if (!success) {
            revert KipuBank__TransferFailed();
        }
    }


    // VIEW FUNCTIONS

    /// @notice Returns the balance of the caller (convenience).
    function getBalance() external view returns (uint256) {
        return s_balances[msg.sender];
    }

    /// @notice Returns the balance of any user.
    function balanceOf(address user) external view returns (uint256) {
        return s_balances[user];
    }

    /// @notice Returns total ETH held by the contract (wei).
    function getTotalSupply() external view returns (uint256) {
        return s_totalSupply;
    }
    

    /// @notice Returns aggregated bank stats in one call.
    /// @return cap Global cap (wei).
    /// @return perTxLimit Withdraw per-tx cap (wei).
    /// @return total Current total supply (wei).
    /// @return dCount Number of successful deposits.
    /// @return wCount Number of successful withdrawals.
    function getBankStats() external view returns (uint256 cap, uint256 perTxLimit, uint256 total, uint256 dCount, uint256 wCount)
    {
        return (bankCap, withdrawalLimit, s_totalSupply, depositCount, withdrawalCount);
    }


    // PRIVATE FUNCTIONS


    
     /// @notice Internal function to handle logging and event emission for transactions
     /// @param _user The user performing the transaction
     /// @param _amount The amount of the transaction
     /// @param _isDeposit A boolean to indicate if the transaction is a deposit (true) or withdrawal (false)
     
    function _logTransaction(address _user, uint256 _amount, bool _isDeposit) private {
        if (_isDeposit) {
            depositCount++;
            emit Deposit(_user, _amount);
        } else {
            withdrawalCount++;
            emit Withdrawal(_user, _amount);
        }
    }
}
