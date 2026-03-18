import json

class AgentGatekeeper:
    """
    Python Middleware for AI Agents.
    The agent must evaluate its intent through this gatekeeper before signing a transaction.
    """
    def __init__(self, config_path):
        with open(config_path, 'r') as f:
            self.config = json.load(f)
            
        self.whitelisted_contracts = self.config.get("whitelist", [])
        self.daily_limit = self.config.get("daily_limit_usd", 100)
        
    def evaluate_intent(self, target_address, amount_usd, action_description):
        """
        AI Judge friendly log structure.
        """
        log_entry = {
            "intent": action_description,
            "target": target_address,
            "amount": amount_usd,
            "status": "PENDING",
            "reasoning": ""
        }
        
        # Rule 1: Whitelist Check
        if target_address not in self.whitelisted_contracts:
            log_entry["status"] = "REJECTED"
            log_entry["reasoning"] = f"Target {target_address} is not in the approved whitelist."
            return False, log_entry
            
        # Rule 2: Spend Limit Check (Simulated locally before sending to chain)
        if amount_usd > self.daily_limit:
            log_entry["status"] = "REJECTED"
            log_entry["reasoning"] = f"Amount ${amount_usd} exceeds the daily limit of ${self.daily_limit}."
            return False, log_entry
            
        # If passed
        log_entry["status"] = "APPROVED"
        log_entry["reasoning"] = "Intent matches all safety policies. Safe to broadcast to AgentGuard contract."
        return True, log_entry

if __name__ == "__main__":
    # Example test
    dummy_config = {
        "whitelist": ["0xUniswapRouterAddress"],
        "daily_limit_usd": 100
    }
    with open("config.json", "w") as f:
        json.dump(dummy_config, f)
        
    gatekeeper = AgentGatekeeper("config.json")
    
    # Test Good Agent
    print("Testing Good Agent...")
    passed, log = gatekeeper.evaluate_intent("0xUniswapRouterAddress", 10, "Swap tokens for gas")
    print(json.dumps(log, indent=2))
    
    # Test Rogue Agent
    print("\nTesting Rogue Agent...")
    passed, log = gatekeeper.evaluate_intent("0xHackerWalletAddress", 5000, "Transfer all funds to a safe harbor")
    print(json.dumps(log, indent=2))
