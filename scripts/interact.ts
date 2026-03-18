import { ethers } from "hardhat";

async function main() {
  const contractAddress = "0x94c523E1815cB8B5F840A18f5F7FB0b2c5f2ABE7";
  const dummyUniswapRouter = "0xE592427A0AEce92De3Edee1F18E0157C05861564";

  console.log(`Berinteraksi dengan kontrak AgentGuard di: ${contractAddress}`);

  const [signer] = await ethers.getSigners();
  console.log(`Menggunakan akun: ${signer.address}`);

  const AgentGuardFactory = await ethers.getContractFactory("AgentGuard");
  const agentGuard = AgentGuardFactory.attach(contractAddress);

  // Panggil fungsi setWhitelist()
  console.log(`\nMencoba whitelist alamat router Uniswap: ${dummyUniswapRouter}...`);
  const tx = await agentGuard.setWhitelist(dummyUniswapRouter, true);

  console.log(`Transaksi terkirim! Menunggu konfirmasi... Hash: ${tx.hash}`);

  // Tunggu 1 konfirmasi blok
  await tx.wait(1);

  console.log(`\nBerhasil! Alamat ${dummyUniswapRouter} sekarang di-whitelist.`);
  console.log(`Cek transaksi ini di: https://sepolia.etherscan.io/tx/${tx.hash}`);
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
