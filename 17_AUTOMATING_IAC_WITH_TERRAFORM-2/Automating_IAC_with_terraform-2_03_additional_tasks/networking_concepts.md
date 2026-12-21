# Networking Concepts Documentation

## 1. IP Address

An IP (Internet Protocol) address is a unique numerical label assigned to every device connected to a computer network. It serves two primary functions: identifying the host or network interface and providing the device's location so data packets can be routed to it across local networks or the internet.  

- IPv4 Address: A 32-bit address formatted in dotted-decimal notation across four octets (e.g., 192.168.1.1). Because IPv4 supports roughly 4.3 billion unique addresses, global address exhaustion led to the development of IPv6.  

- IPv6 Address: A 128-bit address written in hexadecimal and separated by colons (e.g., 2001:0db8:85a3:0000:0000:8a2e:0370:7334). It provides a virtually inexhaustible pool of IP addresses and improves routing efficiency.  

- Public vs. Private IPs: Public IPs are globally unique and routable over the internet, whereas Private IPs (such as 10.0.0.0/8 or 192.168.0.0/16) are reserved for internal local networks and cannot be routed directly on the public internet.

## 2. Subnets

A subnet (subnetwork) is a logical subdivision of a larger IP network. Dividing a network into smaller segments reduces broadcast traffic, improves overall network performance, and strengthens security by isolating resources. 

- Subnet Mask: A 32-bit number that separates an IP address into its network portion and host portion. For example, pairing the IP address 192.168.1.1 with the subnet mask 255.255.255.0 identifies 192.168.1.0 as the network address and .1 as the specific host.  
  
- Subnetting: The practice of partitioning a network into smaller, right-sized subnetworks. Proper subnetting prevents IP address waste and allows administrators to apply distinct security controls (such as firewall rules or Network ACLs) to different network tiers.

## 3. CIDR Notation

Classless Inter-Domain Routing (CIDR) notation is a concise way to represent an IP address alongside its routing prefix (subnet mask), replacing older classful network addressing (Class A, B, and C).  
- Format: Written as an IP address followed by a forward slash and a prefix length number (e.g., 192.168.1.0/24).  

- Slash Notation: The number after the slash indicates how many leading bits are locked for the network portion. In 192.168.1.0/24, the first 24 bits define the network (equivalent to the subnet mask 255.255.255.0), leaving the remaining 8 bits for host addresses (256 total IPs, or 254 usable host IPs).

## 4. IP Routing

IP routing is the process of directing data packets from a source network to a destination network across interconnected routers. Routers examine the destination IP address of incoming packets and determine the optimal next hop.  
- Routing Table: A rule-based table stored on a router or networked host that maps destination IP ranges (CIDR blocks) to specific network interfaces or next-hop gateways.  
  
- Static Routing: Manually defined routes entered by a network administrator. They remain fixed until manually changed, making them predictable but harder to scale in large environments.  
  
- Dynamic Routing: Automated route discovery and updates managed by routing protocols such as OSPF (Open Shortest Path First), BGP (Border Gateway Protocol), and EIGRP, allowing networks to automatically reroute traffic around failures or topology changes.

## 5. Internet Gateways

An Internet Gateway is a network boundary component that bridges a private local network and the public internet, enabling bidirectional communication between internal devices and external services.

- Functionality: Serves as a perimeter router that inspects and forwards outbound requests from internal hosts to the internet and routes valid inbound responses back to the originating device.

- Usage in Cloud: In cloud platforms like AWS, an Internet Gateway (IGW) is a horizontally scaled, redundant Virtual Private Cloud (VPC) component that allows instances in public subnets (with public IPv4 or IPv6 addresses) to send and receive internet traffic.

## 6. Network Address Translation (NAT)

Network Address Translation (NAT) is a method of remapping private IP addresses into one or more public IP addresses as traffic crosses a router or firewall, enabling private network devices to access external networks.

- Types of NAT:
	- Static NAT: Creates a permanent one-to-one mapping between a single private IP address and a single public IP address.
	- Dynamic NAT: Maps a private IP address to an available public IP drawn dynamically from a pool of registered public addresses.
	- PAT (Port Address Translation): Also known as NAT Overload, this is the most common form of NAT. It maps multiple private IP addresses to a single public IP address by assigning each session a unique source port number.
  
- Benefits:
	- Conserves Public IPs: Allows entire internal networks to share a single public IPv4 address.
	- Enhances Security: Masks internal network topology and prevents unsolicited inbound connections from reaching private hosts directly (a key feature of NAT Gateways in cloud private subnets).
	- Enables External Access: Lets devices with non-routable private IPs download updates and reach external APIs seamlessly.

## Summary

Mastering these core networking building blocks is essential for designing reliable on-premises and cloud architectures. IP addresses uniquely identify devices, subnets segment and secure network traffic, and CIDR notation streamlines address allocation. 

Meanwhile, IP routing guides packets across networks, Internet Gateways enable public connectivity, and NAT preserves public IP space while shielding private resources. Together, these technologies power secure, scalable communication across modern distributed systems.