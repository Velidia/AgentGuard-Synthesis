import { buildModule } from "@nomicfoundation/hardhat-ignition/modules";

export default buildModule("AgentGuardModule", (m) => {
  // We use the address user provided earlier as the authorized agent
  const agentAddress = m.getParameter("agent", "0x0BF1F2075820831b40d826950e5768DA9f79C7DA");
  // 100 * 10**18 (assuming standard 18 decimals token like USDC or CELO for daily limit)
  const dailyLimit = m.getParameter("limit", "100000000000000000000");

  const guard = m.contract("AgentGuard", [agentAddress, dailyLimit]);

  return { guard };
});