#include <algorithm>
#include <cctype>
#include <filesystem>
#include <fstream>
#include <iostream>
#include <map>
#include <string>
#include <thread>
#include <sys/utsname.h>
#include <unistd.h>
#include <vector>

namespace fs = std::filesystem;

static std::string read_file(const fs::path& path) {
    std::ifstream in(path);
    std::string value;
    if (in) std::getline(in, value);
    return value;
}

static std::string trim(std::string value) {
    const auto first = value.find_first_not_of(" \t\r\n");
    if (first == std::string::npos) return {};
    const auto last = value.find_last_not_of(" \t\r\n");
    return value.substr(first, last - first + 1);
}

static std::string cpu_model() {
    std::ifstream in("/proc/cpuinfo");
    std::string line;
    while (std::getline(in, line)) {
        if (line.rfind("model name", 0) == 0 || line.rfind("Hardware", 0) == 0) {
            const auto colon = line.find(':');
            if (colon != std::string::npos) return trim(line.substr(colon + 1));
        }
    }
    return "Not reported by the kernel";
}

static unsigned long long memory_kib() {
    std::ifstream in("/proc/meminfo");
    std::string key, unit;
    unsigned long long value = 0;
    while (in >> key >> value >> unit) {
        if (key == "MemTotal:") return value;
    }
    return 0;
}

static std::string gpu_name(const std::string& vendor) {
    if (vendor == "0x10de") return "NVIDIA";
    if (vendor == "0x1002" || vendor == "0x1022") return "AMD";
    if (vendor == "0x8086") return "Intel";
    if (vendor == "0x1af4") return "Virtio / virtual GPU";
    return vendor.empty() ? "Unknown" : "PCI vendor " + vendor;
}

static void section(const std::string& title) {
    std::cout << "\n" << title << "\n" << std::string(title.size(), '-') << "\n";
}

int main() {
    utsname kernel{};
    const bool have_kernel = uname(&kernel) == 0;

    std::cout << "Ps-◇ Hardware & Compatibility Report\n";
    std::cout << "=====================================\n";
    std::cout << "Read-only diagnostic. No settings or files are changed.\n";

    section("System");
    std::cout << "Architecture: " << (have_kernel ? kernel.machine : "unknown") << "\n";
    std::cout << "Kernel: " << (have_kernel ? kernel.release : "unknown") << "\n";
    std::cout << "CPU: " << cpu_model() << "\n";
    const auto cores = std::max(1u, std::thread::hardware_concurrency());
    std::cout << "Logical CPUs: " << cores << "\n";
    const auto mem = memory_kib();
    std::cout << "RAM: " << (mem ? std::to_string(mem / 1024 / 1024) + " GiB" : "unknown") << "\n";
    std::cout << "Firmware: " << (fs::exists("/sys/firmware/efi") ? "UEFI" : "Legacy BIOS or unavailable") << "\n";
    std::ifstream cpuinfo("/proc/cpuinfo");
    std::string cpu_line;
    bool virtualization = false;
    while (std::getline(cpuinfo, cpu_line)) {
        if (cpu_line.rfind("flags", 0) == 0 || cpu_line.rfind("Features", 0) == 0) {
            virtualization = cpu_line.find(" vmx ") != std::string::npos ||
                             cpu_line.find(" svm ") != std::string::npos ||
                             cpu_line.find(" hypervisor ") != std::string::npos;
            break;
        }
    }
    std::cout << "CPU virtualization flag: " << (virtualization ? "present" : "not detected") << "\n";

    section("Graphics");
    bool found_gpu = false;
    const fs::path drm("/sys/class/drm");
    if (fs::exists(drm)) {
        for (const auto& entry : fs::directory_iterator(drm)) {
            const auto name = entry.path().filename().string();
            if (name.rfind("card", 0) != 0 || name.find('-') != std::string::npos) continue;
            const auto device = entry.path() / "device";
            if (!fs::exists(device)) continue;
            const auto vendor = read_file(device / "vendor");
            const auto id = read_file(device / "device");
            std::cout << name << ": " << gpu_name(vendor);
            if (!id.empty()) std::cout << " (PCI device " << id << ")";
            std::cout << "\n";
            found_gpu = true;
        }
    }
    if (!found_gpu) std::cout << "No DRM graphics device detected.\n";
    std::cout << "Vulkan loader: " << (fs::exists("/usr/share/vulkan/icd.d") ? "ICD directory present" : "not detected") << "\n";
    std::cout << "vulkaninfo utility: " << (access("/usr/bin/vulkaninfo", X_OK) == 0 ? "installed" : "not installed") << "\n";

    section("Networking");
    bool found_net = false;
    const fs::path net("/sys/class/net");
    if (fs::exists(net)) {
        for (const auto& entry : fs::directory_iterator(net)) {
            const auto name = entry.path().filename().string();
            if (name == "lo") continue;
            std::cout << name << (fs::exists(entry.path() / "wireless") ? " (Wi-Fi interface)" : "") << "\n";
            found_net = true;
        }
    }
    if (!found_net) std::cout << "No network interface detected.\n";
    std::cout << "NetworkManager: " << (access("/usr/bin/nmcli", X_OK) == 0 ? "available" : "not installed") << "\n";

    section("Windows application compatibility");
    std::cout << "Wine: " << (access("/usr/bin/wine", X_OK) == 0 ? "installed" : "not detected") << "\n";
    std::cout << "Winetricks: " << (access("/usr/bin/winetricks", X_OK) == 0 ? "installed" : "not detected") << "\n";
    std::cout << "DXVK/VKD3D require a working Vulkan driver; presence is not proof that a game is compatible.\n";
    std::cout << "Anti-cheat, kernel drivers, Microsoft Store apps and Windows-only services may not work.\n";

    section("Support bundle");
    std::cout << "For a support request, include this report and the output of: lspci -nnk; lsusb; "
                 "journalctl -b -p warning; inxi -Faz (if installed).\n";
    return 0;
}
