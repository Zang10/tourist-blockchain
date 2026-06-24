const { ethers } = require("hardhat");

async function main() {
  const [deployer] = await ethers.getSigners();
  console.log("Deployer:", deployer.address);

  const TouristDID = await ethers.getContractFactory("TouristDID");

  const touristDID = await TouristDID.deploy();
  console.log("Deploy tx:", touristDID.deploymentTransaction().hash);

  await touristDID.waitForDeployment();

  const address = await touristDID.getAddress();
  console.log("TouristDID deployed to:", address);

  const code = await ethers.provider.getCode(address);
  console.log("Code length:", code.length); // MUST be > 2
}

main().catch((e) => {
  console.error(e);
  process.exit(1);
});