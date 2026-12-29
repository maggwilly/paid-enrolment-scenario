# Reference scenario for a paid enrolment

Reference scenario. The systems and the data are fictitious.

A customer books a seat in a class and pays. Four Apache Camel applications keep the reservation, the payment, the confirmation and the accounting in agreement, including when the payment is declined or the ERP is down.

The scenario is described in [Taking a paid enrolment across four systems](https://blog.rmia.io/paid-enrolment-across-four-systems/) and, in French, in [Encaisser une inscription qui traverse quatre systèmes](https://blog.rmia.io/fr/encaisser-inscription-qui-traverse-quatre-systemes/).

![The caller goes through the gateway to the enrolment; the enrolment calls three applications, each in front of a simulated system](schema/paid-enrolment.en.drawio.svg)

## Contents

| Folder | Content |
|---|---|
| `simulators/` | the three simulated systems as WireMock mappings, with a compose file |
| `simulators/platform/` | the same three systems as one Camel integration, for an environment where WireMock cannot be deployed |
| `journeys/` | the three requests to replay |
| `run-local.sh` | starts the four applications on one machine |
| `schema/` | the diagram, in English and in French, with its draw.io source |

The four applications are not in this repository. They are in [maggwilly/mule-api-led-camel](https://github.com/maggwilly/mule-api-led-camel), under `apps/`: `enrollment-papi` for the enrolment, `studio-sapi`, `payments-sapi` and `finerp-sapi` for the access to each system. The local run described below used its commit `44f6ce4`.

## What you need

- a JDK and Maven (the local run used OpenJDK 21 and Maven 3.9.9);
- Docker, for the simulated systems;
- `bash` and `curl`.

## Start

```bash
# 1. the four applications
git clone https://github.com/maggwilly/mule-api-led-camel.git
git -C mule-api-led-camel checkout 44f6ce4
for app in studio-sapi payments-sapi finerp-sapi enrollment-papi; do
  mvn -q -B -f mule-api-led-camel/apps/$app/pom.xml package -DskipTests
done

# 2. the three simulated systems, on port 9090 of this machine only
docker compose -f simulators/compose.yaml up -d

# 3. start the applications, each on the port of its own settings (8082 for the enrolment)
export STUDIO_APIKEY=any PROCESSOR_APIKEY=any FINERP_PASSWORD=any SAPI_CLIENTSECRET=any
bash run-local.sh mule-api-led-camel logs
```

The first argument of `run-local.sh` is the folder of the clone, the second is the folder that receives the logs and the process identifiers.

Each application needs one secret to start. The simulators accept any value, which is why `any` is enough here. Do not write a real value in a file.

The first request after startup is slower than the next ones.

These files ran on 28 December 2026. The sequence above was not replayed from a fresh clone of this repository.

## The three journeys

| Script | What it sends | Expected answer |
|---|---|---|
| `journeys/1-enrolled.sh` | an active student, an open class, an accepted card | 201, enrolment confirmed, receivable synchronised |
| `journeys/2-payment-declined.sh` | the same, with a declined card | 422 `PAYMENT_DECLINED`, and the seat is released |
| `journeys/3-erp-unavailable.sh` | a student for whom the simulated ERP answers 503 | 201, enrolment confirmed, receivable pending |

`ENROLLMENT_URL` replaces the local address of the enrolment, for instance with the address of a gateway.

After each journey, the request journal of the simulator shows what each system received:

```bash
curl -s http://localhost:9090/__admin/requests
```

This journal prints the `Authorization` and `X-Api-Key` headers. Remove them before you share an output or a capture.

## What was run

The three journeys gave the expected answers on 28 December 2026, once on a local machine with Camel 4.22.1 on Quarkus 3.40.1.2, and once in a development environment of RMIA Platform with the integration of `simulators/platform/`.

## Stop

```bash
kill $(cat logs/*.pid)
docker compose -f simulators/compose.yaml down
```

## Licence

MIT, see [LICENSE](LICENSE).
