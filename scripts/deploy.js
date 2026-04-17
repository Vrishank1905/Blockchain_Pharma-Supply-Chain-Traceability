const hre = require("hardhat");

async function main() {
  const Pharma = await hre.ethers.getContractFactory("PharmaSupplyChain");

  const pharma = await Pharma.deploy();

  await pharma.waitForDeployment(); // ✅ correct for ethers v6

  const address = await pharma.getAddress();

  console.log("PharmaSupplyChain deployed to:", address);
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
