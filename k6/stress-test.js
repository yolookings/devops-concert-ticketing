import http from 'k6/http';
import { check, sleep } from 'k6';

// ==========================================
// Performance Load Test Options (1,000 VUs)
// ==========================================
export const options = {
  stages: [
    { duration: '30s', target: 100 },  // Phase 1: Warmup & Initial login rush
    { duration: '2m', target: 1000 },  // Phase 2: Peak ticket sale war spike (1,000 Concurrent VUs)
    { duration: '1m', target: 1000 },  // Phase 3: Steady state soak testing under extreme traffic
    { duration: '30s', target: 0 },    // Phase 4: Cool down and sessions closing
  ],
  thresholds: {
    // Quality Gates (SLA Rules)
    http_req_failed: ['rate<0.01'],    // Assert packet drops are below 1% (High Availability proof)
    http_req_duration: ['p(95)<500'], // Assert 95% of requests complete in under 500ms
  },
};

// Target base URL (Replace with your actual public Load Balancer IP/domain)
const BASE_URL = __ENV.TARGET_URL || 'http://20.232.148.92';

export default function () {
  // Simulate natural user pacing delay between actions (1s - 2.5s)
  const pacingDelay = Math.random() * 1.5 + 1.0;

  // ------------------------------------------
  // Scenario 1: Load Web Frontend (80% weight)
  // ------------------------------------------
  if (Math.random() < 0.8) {
    const res = http.get(`${BASE_URL}/`);
    
    check(res, {
      'frontend-response-200': (r) => r.status === 200,
      'frontend-served-by-nginx': (r) => r.body.includes('Global Synths') || r.body.includes('root'),
    });
    
    sleep(pacingDelay);
  } 
  
  // ------------------------------------------
  // Scenario 2: High Concurrency API Booking (20% weight)
  // ------------------------------------------
  else {
    const payload = JSON.stringify({
      // Simulate booking random seat selections between 1 and 40
      seats: [
        Math.floor(Math.random() * 40) + 1,
        Math.floor(Math.random() * 40) + 1
      ].filter((v, i, a) => a.indexOf(v) === i) // Unique seat IDs
    });

    const params = {
      headers: {
        'Content-Type': 'application/json',
      },
    };

    const res = http.post(`${BASE_URL}/api/book`, payload, params);

    // Assert responses under high volume concurrency
    check(res, {
      'api-served-successfully': (r) => r.status === 201 || r.status === 409, // 201 Created or 409 Sold-Out (both indicate logical success, not crash!)
      'server-header-exists': (r) => r.headers['X-Backend-Host'] !== undefined,
    });

    sleep(pacingDelay);
  }
}
