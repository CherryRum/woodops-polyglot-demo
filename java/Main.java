import com.sun.net.httpserver.HttpServer;
import java.io.IOException;
import java.net.InetSocketAddress;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Paths;

public class Main {
    public static void main(String[] args) throws IOException {
        String commit = new String(Files.readAllBytes(Paths.get("COMMIT")), StandardCharsets.UTF_8).trim();
        int port = Integer.parseInt(System.getenv().getOrDefault("PORT", "18401"));
        byte[] body = String.format(
            "{\"status\":\"ok\",\"language\":\"java\",\"commit\":\"%s\",\"runtime\":\"%s\"}\n",
            commit, System.getProperty("java.version")).getBytes(StandardCharsets.UTF_8);
        HttpServer server = HttpServer.create(new InetSocketAddress("127.0.0.1", port), 0);
        server.createContext("/", exchange -> {
            String path = exchange.getRequestURI().getPath();
            try {
                if (!"GET".equals(exchange.getRequestMethod())) {
                    exchange.sendResponseHeaders(405, -1);
                } else if (path.equals("/") || path.equals("/health") || path.equals("/healthz")) {
                    exchange.getResponseHeaders().add("Content-Type", "application/json");
                    exchange.sendResponseHeaders(200, body.length);
                    exchange.getResponseBody().write(body);
                } else {
                    exchange.sendResponseHeaders(404, -1);
                }
            } finally {
                exchange.close();
            }
        });
        server.start();
        System.out.println("java " + commit + " listening on 127.0.0.1:" + port);
    }
}
