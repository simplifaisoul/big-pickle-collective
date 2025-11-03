#!/bin/bash

# Simple Big Pickle Deployment - 10 Instances
# Uses Python web servers instead of Docker for demo

echo "🥒 Starting Big Pickle Deployment - 10 Python Instances"
echo "======================================================="

# Create 10 instances on different ports
for i in {1..10}; do
    PORT=$((8000 + i))
    echo "🚀 Starting instance $i on port $PORT"
    
    # Create a simple HTML page for each instance
    cat > instance_$i.html << EOF
<!DOCTYPE html>
<html>
<head>
    <title>Big Pickle Instance $i</title>
    <style>
        body { 
            font-family: Arial, sans-serif; 
            background: linear-gradient(135deg, #2ECC40, #FF851B);
            color: white;
            text-align: center;
            padding: 50px;
        }
        .pickle {
            font-size: 100px;
            animation: bounce 2s infinite;
        }
        @keyframes bounce {
            0%, 20%, 50%, 80%, 100% { transform: translateY(0); }
            40% { transform: translateY(-30px); }
            60% { transform: translateY(-15px); }
        }
        .stats {
            background: rgba(0,0,0,0.3);
            padding: 20px;
            border-radius: 10px;
            margin: 20px auto;
            max-width: 600px;
        }
    </style>
</head>
<body>
    <div class="pickle">🥒</div>
    <h1>Big Pickle Instance #$i</h1>
    <div class="stats">
        <h2>Instance Details</h2>
        <p><strong>Instance ID:</strong> $i</p>
        <p><strong>Port:</strong> $PORT</p>
        <p><strong>Status:</strong> 🟢 Running</p>
        <p><strong>Response Time:</strong> <span id="response-time">Calculating...</span></p>
        <p><strong>Uptime:</strong> <span id="uptime">0s</span></p>
    </div>
    
    <script>
        // Simulate response time
        document.getElementById('response-time').textContent = 
            Math.floor(Math.random() * 50 + 10) + 'ms';
        
        // Uptime counter
        let seconds = 0;
        setInterval(() => {
            seconds++;
            document.getElementById('uptime').textContent = seconds + 's';
        }, 1000);
        
        // Add some interactivity
        document.querySelector('.pickle').addEventListener('click', function() {
            this.style.transform = 'rotate(360deg)';
            setTimeout(() => {
                this.style.transform = 'rotate(0deg)';
            }, 500);
        });
    </script>
</body>
</html>
EOF

    # Start a simple Python web server for each instance
    python3 -m http.server $PORT > instance_$i.log 2>&1 &
    PID=$!
    echo "✅ Instance $i started with PID $PID on port $PORT"
    echo $PID > instance_$i.pid
    
    # Give it a moment to start
    sleep 1
done

echo ""
echo "🎉 10 Big Pickle Instances Launched!"
echo "===================================="
echo ""
echo "🌐 Access URLs:"
for i in {1..10}; do
    PORT=$((8000 + i))
    echo "  - Instance $i: http://localhost:$PORT"
done
echo ""
echo "📊 Quick Test:"
echo "  - Test all instances: for i in {1..10}; do curl -s http://localhost:$((8000 + i))/instance_$i.html | head -1; done"
echo ""
echo "🛑 Stop all instances: ./stop_instances.sh"
echo ""
echo "🔍 Monitor: tail -f instance_*.log"

# Create stop script
cat > stop_instances.sh << 'EOF'
#!/bin/bash
echo "🛑 Stopping all Big Pickle instances..."
for i in {1..10}; do
    if [ -f instance_$i.pid ]; then
        PID=$(cat instance_$i.pid)
        if kill -0 $PID 2>/dev/null; then
            kill $PID
            echo "✅ Stopped instance $i (PID $PID)"
        else
            echo "⚠️  Instance $i already stopped"
        fi
        rm -f instance_$i.pid
    fi
done
echo "🎉 All instances stopped!"
EOF

chmod +x stop_instances.sh