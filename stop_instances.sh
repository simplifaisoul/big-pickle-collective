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
