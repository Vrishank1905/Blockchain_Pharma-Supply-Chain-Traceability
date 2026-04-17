const hre = require("hardhat");

async function main() {

  const contractAddress = "0x5FbDB2315678afecb367f032d93F642f64180aa3";

  const Pharma = await hre.ethers.getContractFactory("PharmaSupplyChain");
  const pharma = await Pharma.attach(contractAddress);

  const [regulator, distributor, pharmacy] = await hre.ethers.getSigners();

  console.log("Regulator:", regulator.address);
  console.log("Distributor:", distributor.address);
  console.log("Pharmacy:", pharmacy.address);

  // Assign Roles
  await (await pharma.assignRole(distributor.address, 2)).wait(); // Distributor
  await (await pharma.assignRole(pharmacy.address, 3)).wait();    // Pharmacy

  console.log("Roles assigned!");

  // Create Batch (by regulator who is Manufacturer)
  await (await pharma.createBatch(
    "BATCH100",
    "Ibuprofen",
    "Pharma Inc",
    20271231
  )).wait();

  console.log("Batch created!");

  // Transfer to Distributor
  await (await pharma.transferOwnership(
    "BATCH100",
    distributor.address
  )).wait();

  console.log("Transferred to Distributor!");

  // Transfer to Pharmacy
  await (await pharma.connect(distributor).transferOwnership(
    "BATCH100",
    pharmacy.address
  )).wait();

  console.log("Transferred to Pharmacy!");

  // Get Ownership History
  const history = await pharma.getOwnershipHistory("BATCH100");

  console.log("Ownership History:");
  console.log(history);
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});