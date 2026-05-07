"use client";

import Link from "next/link";
import ConnectWallet from "@/components/ConnectWallet";

export default function Navbar() {
  return (
    <nav className="border-b border-gray-800 bg-gray-950">
      <div className="max-w-6xl mx-auto px-4 py-4 flex items-center justify-between">
        <div className="flex items-center gap-8">
          <Link href="/" className="text-xl font-bold text-white">
            DAO Treasury
          </Link>
          <div className="flex gap-6">
            <Link
              href="/"
              className="text-gray-400 hover:text-white transition"
            >
              Dashboard
            </Link>
            <Link
              href="/proposals"
              className="text-gray-400 hover:text-white transition"
            >
              Proposals
            </Link>
            <Link
              href="/create-proposal"
              className="text-gray-400 hover:text-white transition"
            >
              Create Proposal
            </Link>
          </div>
        </div>
        <ConnectWallet />
      </div>
    </nav>
  );
}
