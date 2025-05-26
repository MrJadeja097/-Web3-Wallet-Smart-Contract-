import { ethers } from "./ethers-6.7.esm.min.js";

const abi = [
  {
    type: "constructor",
    inputs: [{ name: "_pricefeed", type: "address", internalType: "address" }],
    stateMutability: "nonpayable",
  },
  { type: "receive", stateMutability: "payable" },
  {
    type: "function",
    name: "addToWallet",
    inputs: [],
    outputs: [],
    stateMutability: "payable",
  },
  {
    type: "function",
    name: "createWallet",
    inputs: [{ name: "_name", type: "string", internalType: "string" }],
    outputs: [],
    stateMutability: "nonpayable",
  },
  {
    type: "function",
    name: "getOwner",
    inputs: [],
    outputs: [{ name: "", type: "address", internalType: "address" }],
    stateMutability: "view",
  },
  {
    type: "function",
    name: "getTransactions",
    inputs: [{ name: "index", type: "uint256", internalType: "uint256" }],
    outputs: [
      {
        name: "",
        type: "tuple",
        internalType: "struct cryptoWallet.Transaction",
        components: [
          { name: "from", type: "address", internalType: "address" },
          { name: "to", type: "address", internalType: "address" },
          { name: "amount", type: "uint256", internalType: "uint256" },
          {
            name: "status",
            type: "uint8",
            internalType: "enum cryptoWallet.Status",
          },
          { name: "detail", type: "string", internalType: "string" },
          {
            name: "transactionTimeStamp",
            type: "uint256",
            internalType: "uint256",
          },
        ],
      },
    ],
    stateMutability: "view",
  },
  {
    type: "function",
    name: "keys",
    inputs: [{ name: "", type: "uint256", internalType: "uint256" }],
    outputs: [{ name: "", type: "address", internalType: "address" }],
    stateMutability: "view",
  },
  {
    type: "function",
    name: "myBalance",
    inputs: [],
    outputs: [{ name: "", type: "uint256", internalType: "uint256" }],
    stateMutability: "view",
  },
  {
    type: "function",
    name: "seeContractValue",
    inputs: [],
    outputs: [{ name: "", type: "uint256", internalType: "uint256" }],
    stateMutability: "view",
  },
  {
    type: "function",
    name: "showAllTransactions",
    inputs: [],
    outputs: [{ name: "", type: "string[]", internalType: "string[]" }],
    stateMutability: "view",
  },
  {
    type: "function",
    name: "showAllUsers",
    inputs: [],
    outputs: [
      { name: "", type: "string[]", internalType: "string[]" },
      { name: "", type: "address[]", internalType: "address[]" },
    ],
    stateMutability: "view",
  },
  {
    type: "function",
    name: "transactions",
    inputs: [{ name: "", type: "uint256", internalType: "uint256" }],
    outputs: [
      { name: "from", type: "address", internalType: "address" },
      { name: "to", type: "address", internalType: "address" },
      { name: "amount", type: "uint256", internalType: "uint256" },
      {
        name: "status",
        type: "uint8",
        internalType: "enum cryptoWallet.Status",
      },
      { name: "detail", type: "string", internalType: "string" },
      {
        name: "transactionTimeStamp",
        type: "uint256",
        internalType: "uint256",
      },
    ],
    stateMutability: "view",
  },
  {
    type: "function",
    name: "transfer",
    inputs: [
      { name: "_to", type: "address", internalType: "address" },
      { name: "_value", type: "uint256", internalType: "uint256" },
    ],
    outputs: [],
    stateMutability: "payable",
  },
  {
    type: "function",
    name: "users",
    inputs: [{ name: "", type: "address", internalType: "address" }],
    outputs: [{ name: "", type: "string", internalType: "string" }],
    stateMutability: "view",
  },
  {
    type: "function",
    name: "wallet",
    inputs: [{ name: "", type: "address", internalType: "address" }],
    outputs: [{ name: "", type: "uint256", internalType: "uint256" }],
    stateMutability: "view",
  },
  {
    type: "function",
    name: "withdraw",
    inputs: [{ name: "_value", type: "uint256", internalType: "uint256" }],
    outputs: [],
    stateMutability: "payable",
  },
  {
    type: "function",
    name: "withdraw",
    inputs: [],
    outputs: [],
    stateMutability: "payable",
  },
  {
    type: "error",
    name: "StringsInsufficientHexLength",
    inputs: [
      { name: "value", type: "uint256", internalType: "uint256" },
      { name: "length", type: "uint256", internalType: "uint256" },
    ],
  },
];
const contractAddress = "0x9fe46736679d2d9a65f0992f2272de9f3c7fa6e0";

const connect = document.getElementById("connect");
const createWallet = document.getElementById("createwallet");
const showAllUsers = document.getElementById("showAllUsers");
const addToWallet = document.getElementById("addToWallet");
const seeContractValue = document.getElementById("seeContractValue");
const seeMyBalance = document.getElementById("seeMyBalance");
const seeMyBalanceInWallet = document.getElementById("seeMyBalanceInWallet");

connect.addEventListener("click", async () => {
  console.log("Hello");
  if (typeof window.ethereum !== "undefined") {
    try {
      await ethereum.request({ method: "eth_requestAccounts" });
      connect.innerHTML = "Connected";
      const accounts = await ethereum.request({ method: "eth_accounts" });
      console.log(accounts);
    } catch (error) {
      console.log(error);
    }
  } else {
    connect.innerHTML = "Please install MetaMask";
  }
});

createWallet.addEventListener("click", async () => {
  // const provieder = new ethers.provieder.Web3Provider(window.ethereum);
  document.getElementById("walletCreationError").innerHTML = "";
  if (typeof window.ethereum !== "undefined") {
    const provider = new ethers.BrowserProvider(window.ethereum);
    const signer = await provider.getSigner();
    const contract = new ethers.Contract(contractAddress, abi, signer);

    try {
      let stringName = document.getElementById("userName").value;
      console.log(stringName);
      let responseTime = await contract.createWallet(stringName);
      await responseTime.wait(1);
      document.getElementById("userName").innerHTML = "";
    } catch (error) {
      console.log("Error while creating wallet : ", error.reason);
      document.getElementById("walletCreationError").innerHTML = error.reason;
    }
  } else {
    connect.innerHTML = "Please install MetaMask";
  }
});

showAllUsers.addEventListener("click", async () => {
  document.getElementById("displayUsersError").innerHTML = "";
  document.getElementById("users").innerHTML = "";
  if (typeof window.ethereum !== "undefined") {
    const provider = new ethers.BrowserProvider(window.ethereum);
    const signer = await provider.getSigner();
    const contract = new ethers.Contract(contractAddress, abi, signer);

    try {
      let abiEncodedData = await contract.showAllUsers();
      if (abiEncodedData.length > 0) {
        for (let i = 0; i < abiEncodedData[0].length; i++) {
          let usersDiv = document.createElement("div");
          usersDiv.setAttribute("id", `user${i}`);

          let userNameP = document.createElement("p");
          userNameP.setAttribute("id", `userName${i}`);

          userNameP.innerHTML = `${abiEncodedData[0][i]} : ${abiEncodedData[1][i]}`;

          usersDiv.appendChild(userNameP);

          document.getElementById("users").appendChild(usersDiv);
        }
      } else {
        document.getElementById("displayUsersError").innerHTML =
          "No Users have created Wallet.";
      }
    } catch (error) {
      console.log("Error while creating wallet : ", error);
      document.getElementById("displayUsersError").innerHTML =
        "No Users have created Wallet.";
    }
  } else {
    connect.innerHTML = "Please install MetaMask";
  }
});

addToWallet.addEventListener("click", async () => {
  document.getElementById("addToWalletError").innerHTML = "";
  const ethAmount = document.getElementById("addToWalletInput").value;
  if (typeof window.ethereum !== "undefined") {
    const provider = new ethers.BrowserProvider(window.ethereum);
    const signer = await provider.getSigner();
    const contract = new ethers.Contract(contractAddress, abi, signer);

    let balance = ethers.formatUnits(
      BigInt(await provider.getBalance(signer.address)),
      "ether"
    );
    console.log("Balance : ", balance, "Ether");

    try {
      let transactionResponse = await contract.addToWallet({
        value: ethers.parseEther(ethAmount),
      });
      await transactionResponse.wait(1);
    } catch (error) {
      console.log(error.reason);
      document.getElementById("addToWalletError").innerHTML = error.reason;
    }
  } else {
    connect.innerHTML = "Please install MetaMask";
  }
});

seeContractValue.addEventListener("click", async () => {
  document.getElementById("ContractValue").innerHTML = "";
  document.getElementById("seeContractValueError").innerHTML = "";
  if (typeof window.ethereum !== "undefined") {
    const provider = new ethers.BrowserProvider(window.ethereum);
    try {
      let balance = ethers.formatUnits(
        BigInt(await provider.getBalance(contractAddress)),
        "ether"
      );
      document.getElementById(
        "ContractValue"
      ).innerHTML = ` Contract Value : ${balance} Ethers.`;
    } catch (error) {
      console.log(error);
      document.getElementById("seeContractValueError").innerHTML = error.reason;
    }
  } else {
    connect.innerHTML = "Please install MetaMask";
  }
});

seeMyBalance.addEventListener("click", async () => {
  document.getElementById("MyBalance").innerHTML = "";
  document.getElementById("seeMyBalanceError").innerHTML = "";
  if (typeof window.ethereum !== "undefined") {
    const provider = new ethers.BrowserProvider(window.ethereum);
    const signer = await provider.getSigner();
    try {
      let balance = ethers.formatUnits(
        BigInt(await provider.getBalance(signer.address)),
        "ether"
      );
      document.getElementById(
        "MyBalance"
      ).innerHTML = ` Your Value : ${balance} Ethers.`;
    } catch (error) {
      console.log(error);
      document.getElementById("seeMyBalanceError").innerHTML = error.reason;
    }
  } else {
    connect.innerHTML = "Please install MetaMask";
  }
});

seeMyBalanceInWallet.addEventListener("click", async () => {
  document.getElementById("myBalanceInWallet").innerHTML = "";
  document.getElementById("seeMyBalanceError").innerHTML = "";
  if (typeof window.ethereum !== "undefined") {
    const provider = new ethers.BrowserProvider(window.ethereum);
    const signer = await provider.getSigner();
    const contract = new ethers.Contract(contractAddress, abi, signer);

    try {
      let balance = ethers.formatUnits(
        BigInt(await contract.myBalance()),
        "ether"
      );
      document.getElementById(
        "myBalanceInWallet"
      ).innerHTML = ` Your Balance in Wallet : ${balance} Ethers.`;
    } catch (error) {
      console.log(error);
      document.getElementById("seeMyBalanceInWalletError").innerHTML = error.reason;
    }
  } else {
    connect.innerHTML = "Please install MetaMask";
  }
});
