
import SwiftUI
import Network
import UIKit

@main
struct iDroidSecApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    @State private var host = ""
    @State private var port = "443"
    @State private var result = "Ready"
    @State private var isChecking = false
    @State private var connection: NWConnection?

    private let green = Color(
        red: 0.20,
        green: 0.92,
        blue: 0.52
    )

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    VStack(spacing: 8) {
                        Image(systemName: "shield.lefthalf.filled")
                            .font(.system(size: 48))
                            .foregroundColor(green)

                        Text("iDroidSec")
                            .font(.largeTitle.bold())
                            .foregroundColor(green)

                        Text("MOBILE SECURITY TOOLKIT")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    .padding(.top, 25)

                    VStack(alignment: .leading, spacing: 12) {
                        Label("Device information",
                              systemImage: "iphone")

                        infoRow("Device", UIDevice.current.model)
                        infoRow("iOS", UIDevice.current.systemVersion)
                        infoRow("App", "iDroidSec 1.0")
                    }
                    .panel()

                    VStack(alignment: .leading, spacing: 15) {
                        Label("Network diagnostics",
                              systemImage: "network")

                        TextField("Hostname or IP address",
                                  text: $host)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                            .padding()
                            .background(Color.black.opacity(0.3))
                            .clipShape(RoundedRectangle(cornerRadius: 10))

                        TextField("TCP port", text: $port)
                            .keyboardType(.numberPad)
                            .padding()
                            .background(Color.black.opacity(0.3))
                            .clipShape(RoundedRectangle(cornerRadius: 10))

                        Button {
                            checkConnection()
                        } label: {
                            HStack {
                                if isChecking {
                                    ProgressView()
                                        .tint(.black)
                                }

                                Text(isChecking
                                     ? "Checking..."
                                     : "Test connection")
                                    .fontWeight(.bold)
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(green)
                            .foregroundColor(.black)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .disabled(isChecking)

                        Text(result)
                            .font(.subheadline)
                            .foregroundColor(green)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .panel()

                    VStack(alignment: .leading, spacing: 10) {
                        Label("About", systemImage: "info.circle")

                        Text("iDroidSec provides basic network diagnostics for devices and services you are authorised to test.")
                            .font(.footnote)
                            .foregroundColor(.gray)
                    }
                    .panel()

                    Text("iDroidSec • Version 1.0")
                        .font(.caption)
                        .foregroundColor(.gray)
                        .padding()
                }
                .padding()
            }
            .background(Color(red: 0.035, green: 0.055, blue: 0.045))
            .toolbar(.hidden, for: .navigationBar)
        }
        .preferredColorScheme(.dark)
    }

    func infoRow(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title).foregroundColor(.gray)
            Spacer()
            Text(value).foregroundColor(.white)
        }
        .font(.subheadline)
    }

    func checkConnection() {
        let cleanHost = host.trimmingCharacters(in: .whitespaces)

        guard !cleanHost.isEmpty,
              let portNumber = UInt16(port),
              portNumber > 0 else {
            result = "Enter a valid hostname and port."
            return
        }

        connection?.cancel()

        let endpoint = NWEndpoint.Host(cleanHost)
        let remotePort = NWEndpoint.Port(rawValue: portNumber)!

        let newConnection = NWConnection(
            host: endpoint,
            port: remotePort,
            using: .tcp
        )

        connection = newConnection
        isChecking = true
        result = "Connecting..."

        newConnection.stateUpdateHandler = { state in
            DispatchQueue.main.async {
                switch state {
                case .ready:
                    result = "Connection successful!"
                    isChecking = false
                    newConnection.cancel()

                case .failed(let error):
                    result = "Connection failed: \(error.localizedDescription)"
                    isChecking = false
                    newConnection.cancel()

                case .cancelled:
                    break

                default:
                    break
                }
            }
        }

        newConnection.start(queue: .global())
    }
}

extension View {
    func panel() -> some View {
        self
            .padding()
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(red: 0.08, green: 0.13, blue: 0.10))
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay {
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.green.opacity(0.25), lineWidth: 1)
            }
    }
}
