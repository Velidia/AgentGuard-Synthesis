// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title AgentGuard
 * @dev A trust layer for AI Agents. Prevents unauthorized or excessive spending.
 *      Designed for the Synthesis Hackathon Open Track.
 */
contract AgentGuard {
    address public owner;
    address public agent;
    
    // Configurable limits
    uint256 public dailySpendLimit;
    mapping(uint256 => uint256) public dailySpent; // Day => Amount
    
    // Approved destinations (e.g., Uniswap Router)
    mapping(address => bool) public whitelistedContracts;

    event AgentActionApproved(address target, uint256 value, bytes data);
    event AgentActionRejected(string reason);

    modifier onlyOwner() {
        require(msg.sender == owner, "Not owner");
        _;
    }

    modifier onlyAgent() {
        require(msg.sender == agent, "Not authorized agent");
        _;
    }

    constructor(address _agent, uint256 _dailyLimit) {
        owner = msg.sender;
        agent = _agent;
        dailySpendLimit = _dailyLimit;
    }

    // --- Owner Configuration ---
    
    function setWhitelist(address target, bool status) external onlyOwner {
        whitelistedContracts[target] = status;
    }

    function setDailyLimit(uint256 newLimit) external onlyOwner {
        dailySpendLimit = newLimit;
    }

    // --- Agent Execution ---

    /**
     * @dev The gatekeeper function. The agent must call this to execute an action.
     *      It enforces the whitelist and the daily spend limit.
     */
    function executeAgentAction(address target, uint256 value, bytes calldata data) external onlyAgent returns (bool, bytes memory) {
        // 1. Check Whitelist
        if (!whitelistedContracts[target]) {
            emit AgentActionRejected("Target not whitelisted");
            revert("Target not whitelisted");
        }

        // 2. Check Spend Limit
        uint256 today = block.timestamp / 1 days;
        if (dailySpent[today] + value > dailySpendLimit) {
            emit AgentActionRejected("Daily spend limit exceeded");
            revert("Daily spend limit exceeded");
        }

        // 3. Execute
        dailySpent[today] += value;
        
        (bool success, bytes memory returnData) = target.call{value: value}(data);
        require(success, "Action execution failed");
        
        emit AgentActionApproved(target, value, data);
        return (success, returnData);
    }
}
