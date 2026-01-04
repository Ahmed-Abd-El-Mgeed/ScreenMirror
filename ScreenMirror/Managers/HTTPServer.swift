//
//  HTTPServer.swift
//  ScreenMirror
//
//  Created by Ahmed Abd El Mgeed Sahm on 01/01/2026.
//

import Foundation
import Network

class HTTPServer {
    private let port: Int
    private var listener: NWListener?
    
    init(port: Int) {
        self.port = port
    }
    
    func start() {
        do {
            let params = NWParameters.tcp
            params.allowLocalEndpointReuse = true
            listener = try NWListener(using: params, on: NWEndpoint.Port(integerLiteral: UInt16(port)))
            
            listener?.newConnectionHandler = { [weak self] connection in
                self?.handleConnection(connection)
            }
            
            listener?.start(queue: .main)
            print("✓ HTTP Server started on port \(port)")
        } catch {
            print("✗ Failed to start server: \(error)")
        }
    }
    
    func stop() {
        listener?.cancel()
        listener = nil
        print("✓ HTTP Server stopped")
    }
    
    private func handleConnection(_ connection: NWConnection) {
        connection.start(queue: .main)
        
        connection.receive(minimumIncompleteLength: 1, maximumLength: 65536) { [weak self] data, _, isComplete, error in
            if let data = data, !data.isEmpty {
                let response = self?.createHTMLResponse()
                connection.send(content: response, completion: .contentProcessed({ _ in
                    connection.cancel()
                }))
            }
        }
    }
    
    private func createHTMLResponse() -> Data {
        let html = """
        HTTP/1.1 200 OK
        Content-Type: text/html; charset=utf-8
        Connection: close
        
        <!DOCTYPE html>
        <html>
        <head>
            <meta charset="UTF-8">
            <meta name="viewport" content="width=device-width, initial-scale=1.0">
            <title>Screen Mirror Receiver</title>
            <style>
                * { margin: 0; padding: 0; box-sizing: border-box; }
                body {
                    background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
                    display: flex;
                    justify-content: center;
                    align-items: center;
                    min-height: 100vh;
                    font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
                    color: white;
                }
                .container {
                    text-align: center;
                    padding: 40px;
                    background: rgba(255,255,255,0.1);
                    backdrop-filter: blur(10px);
                    border-radius: 20px;
                    box-shadow: 0 8px 32px rgba(0,0,0,0.2);
                    max-width: 90%;
                }
                h1 {
                    font-size: 2.5em;
                    margin-bottom: 20px;
                    text-shadow: 2px 2px 4px rgba(0,0,0,0.3);
                }
                .status {
                    font-size: 1.2em;
                    margin: 20px 0;
                    opacity: 0.9;
                }
                .spinner {
                    width: 50px;
                    height: 50px;
                    border: 5px solid rgba(255,255,255,0.3);
                    border-top-color: white;
                    border-radius: 50%;
                    animation: spin 1s linear infinite;
                    margin: 30px auto;
                }
                @keyframes spin {
                    to { transform: rotate(360deg); }
                }
                video {
                    max-width: 90vw;
                    max-height: 70vh;
                    border-radius: 15px;
                    box-shadow: 0 10px 40px rgba(0,0,0,0.3);
                    display: none;
                }
                .info {
                    margin-top: 30px;
                    font-size: 0.9em;
                    opacity: 0.8;
                }
            </style>
        </head>
        <body>
            <div class="container">
                <h1>📱 Screen Mirror</h1>
                <div class="status">Waiting for stream...</div>
                <div class="spinner"></div>
                <video id="video" autoplay playsinline muted></video>
                <div class="info">
                    Make sure your iPhone and this device are on the same network
                </div>
            </div>
            <script>
                console.log('✓ Screen Mirror Receiver Ready');
                // TODO: Implement WebSocket/WebRTC connection
                // When stream starts, hide spinner and show video
            </script>
        </body>
        </html>
        """
        return html.data(using: .utf8) ?? Data()
    }
}
